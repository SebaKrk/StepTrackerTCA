//
//  DefaultWatchConnectivityManager.swift
//  HealthHub
//
//  Created by Sebastian Sciuba on 17/09/2025.
//

import Foundation
import OSLog
import SharedModels
import WatchConnectivity

/// Default implementation of `WatchConnectivityManager` backed by `WCSession`.
///
/// Manages the full lifecycle of a WatchConnectivity session:
/// activating the session, tracking connection status via `WatchConnectivityStatusActor`,
/// and exchanging `WatchWorkoutEvent` messages with the paired device.
///
/// Incoming messages (from both `sendMessage` and `transferUserInfo`) are decoded
/// and forwarded through `incomingWorkoutEventStream`.
@preconcurrency
public final class DefaultWatchConnectivityManager: NSObject, WatchConnectivityManager, @unchecked Sendable {

    // MARK: - Internal

    /// Key used to encode/decode `WatchWorkoutEvent` in WCSession message dictionaries.
    static let messageKey = "watchWorkoutEvent"

    /// The underlying WCSession instance.
    private var session: WCSession?

    /// Actor responsible for thread-safe connection status updates.
    let statusActor = WatchConnectivityStatusActor()

    /// Resumed by `activationDidCompleteWith` so that `initializeWatchConnectivity()`
    /// suspends until WCSession is fully activated and `isPaired` is safe to read.
    var activationContinuation: CheckedContinuation<Void, Never>?

    // MARK: - Incoming Event Stream

    /// Lock protecting `eventContinuations` across delegate callbacks and stream subscriptions.
    let continuationLock = NSLock()

    /// Lock making each application-context update one read-change-write step.
    let contextLock = NSLock()

    /// Multicast: each `incomingWorkoutEventStream` subscriber gets its own continuation.
    ///
    /// The previous implementation (single stored continuation, "latest subscriber wins")
    /// was a bug of the `reference_async_stream_multicast` class: the SessionFeature
    /// subscription at workout start FINISHED the app-level listener's stream (`AppTabNewFeature`,
    /// IOS-00098-C) — `.workoutSaved` had no receiver, the plan-link and badge were never created.
    var eventContinuations: [UUID: AsyncStream<WatchWorkoutEvent>.Continuation] = [:]

    /// Events received while NO subscriber was registered (launch race: WCSession is
    /// activated in AppDelegate and can deliver a queued `transferUserInfo` — e.g.
    /// `.workoutSaved` from a previous run — BEFORE the root view's `onAppear` starts
    /// the app-level listener). Replayed in order to the FIRST subscriber, then cleared.
    /// Bounded FIFO — post-end `workoutTick` floods must not evict a lifecycle event.
    var bufferedEvents: [WatchWorkoutEvent] = []

    /// Upper bound for `bufferedEvents` (drop-oldest beyond it).
    static let eventBufferLimit = 16

    /// A stream of `WatchWorkoutEvent` values received from the paired device.
    ///
    /// Each access creates an independent `AsyncStream`; all active subscribers receive
    /// every event (multicast). Terminated/cancelled subscribers are cleaned up via
    /// `onTermination`. The first subscriber additionally receives events buffered
    /// during the no-subscriber window (see `bufferedEvents`).
    public var incomingWorkoutEventStream: AsyncStream<WatchWorkoutEvent> {
        let (stream, continuation) = AsyncStream<WatchWorkoutEvent>.makeStream()
        let id = UUID()
        continuation.onTermination = { [weak self] _ in
            guard let self else { return }
            self.continuationLock.withLock {
                _ = self.eventContinuations.removeValue(forKey: id)
            }
        }
        let replay = continuationLock.withLock { () -> [WatchWorkoutEvent] in
            eventContinuations[id] = continuation
            let buffered = bufferedEvents
            bufferedEvents.removeAll()
            return buffered
        }
        for event in replay {
            continuation.yield(event)
        }
        return stream
    }

    /// Multicast yield — delivers the event to all active subscribers; with zero
    /// subscribers the event is buffered for replay (launch race, review cluster B).
    func yieldIncomingEvent(_ event: WatchWorkoutEvent) {
        let continuations = continuationLock.withLock { () -> [AsyncStream<WatchWorkoutEvent>.Continuation] in
            let values = Array(eventContinuations.values)
            if values.isEmpty {
                bufferedEvents.append(event)
                if bufferedEvents.count > Self.eventBufferLimit {
                    bufferedEvents.removeFirst(bufferedEvents.count - Self.eventBufferLimit)
                }
            }
            return values
        }
        for continuation in continuations {
            continuation.yield(event)
        }
    }

    // MARK: - Lifecycle

    override init() {
        super.init()
    }

    // MARK: - WatchConnectivityManager

    /// Whether WatchConnectivity is supported on this device.
    public var isSupported: Bool {
        get async { WCSession.isSupported() }
    }

    /// Whether an Apple Watch is currently paired. Always returns `false` on watchOS.
    public var isPaired: Bool {
        get async {
            #if os(iOS)
            return session?.isPaired ?? false
            #else
            return false
            #endif
        }
    }

    /// Whether the companion Watch app is installed. Always returns `false` on watchOS.
    public var isWatchAppInstalled: Bool {
        get async {
            #if os(iOS)
            return session?.isWatchAppInstalled ?? false
            #else
            return false
            #endif
        }
    }

    /// Whether the paired device is currently reachable.
    public var isReachable: Bool {
        get async { session?.isReachable ?? false }
    }

    /// The current connection status.
    public var currentStatus: WatchConnectivityStatus {
        get async { await statusActor.status }
    }

    /// Activates the `WCSession` and suspends until activation completes.
    ///
    /// `WCSession.activate()` is a callback-based API — `isPaired` and other
    /// connection properties are only valid inside `activationDidCompleteWith`.
    /// Suspending here ensures callers can safely call `checkConnectionStatus()`
    /// immediately after `await initializeWatchConnectivity()` returns.
    public func initializeWatchConnectivity() async {
        guard WCSession.isSupported() else {
            Logger.wc.error("WatchConnectivity not supported on this device")
            await statusActor.updateStatus(.notSupported)
            return
        }

        // Already activated — no need to wait again.
        if session?.activationState == .activated {
            return
        }

        session = WCSession.default
        session?.delegate = self

        // Suspend until activationDidCompleteWith fires.
        await withCheckedContinuation { continuation in
            activationContinuation = continuation
            session?.activate()
            Logger.wc.info("WCSession activation started — awaiting delegate callback")
        }
    }

    /// Evaluates and returns the current connection status.
    public func checkConnectionStatus() async -> WatchConnectivityStatus {
        guard WCSession.isSupported() else {
            await statusActor.updateStatus(.notSupported)
            return .notSupported
        }

        guard let session else {
            await statusActor.updateStatus(.unknown)
            return .unknown
        }

        #if os(iOS)
        if session.isPaired {
            await statusActor.updateStatus(.ready)
            return .ready
        } else {
            await statusActor.updateStatus(.notPaired)
            return .notPaired
        }
        #else
        await statusActor.updateStatus(.ready)
        return .ready
        #endif
    }

    /// Deactivates the session, resets status, and finishes the event stream.
    public func stopWatchConnectivity() async {
        Logger.wc.info("stopWatchConnectivity — tearing down WCSession")
        session?.delegate = nil
        session = nil
        await statusActor.updateStatus(.unknown)
        let continuations = continuationLock.withLock { () -> [AsyncStream<WatchWorkoutEvent>.Continuation] in
            let values = Array(eventContinuations.values)
            eventContinuations.removeAll()
            return values
        }
        for continuation in continuations {
            continuation.finish()
        }
    }

    // MARK: - Outstanding Transfers Cleanup (R9)

    /// Cancels outstanding file transfers older than 24h after WCSession activation.
    ///
    /// Implements R9 from `WorkoutMirrorLive/CLAUDE.md`. Still `#if DEBUG`: the iPhone
    /// sends no files itself — workout logs travel from the Watch, which deletes each
    /// one once the system confirms its delivery.
    ///
    /// `WCFileStorage` accumulates ghost entries after mid-transfer crashes. Without
    /// periodic cleanup, the system log fills with `enumerateFileTransferResultsWithBlock
    /// could not load file data` warnings. Transfers without `startedAt` metadata are
    /// cancelled defensively (assumed to be legacy entries from before the metadata
    /// convention was introduced).
    func cleanupOutstandingTransfers(_ session: WCSession) {
        #if DEBUG
        let cutoff: TimeInterval = 24 * 60 * 60
        let now = Date.now

        var cancelledFiles = 0
        for transfer in session.outstandingFileTransfers {
            let startedAt = transfer.file.metadata?["startedAt"] as? Date
            let shouldCancel: Bool
            if let startedAt {
                shouldCancel = now.timeIntervalSince(startedAt) > cutoff
            } else {
                shouldCancel = true
            }
            if shouldCancel {
                transfer.cancel()
                cancelledFiles += 1
            }
        }

        if cancelledFiles > 0 {
            Logger.wc.info("[WC] cleanup — cancelled \(cancelledFiles) outstanding file transfers")
            Task {
                await WorkoutFileLogger.shared.log("[WC] cleanup — cancelled \(cancelledFiles) outstanding file transfers (>24h or no startedAt)")
            }
        }
        #endif
    }

    // MARK: - Sending Events

    /// Sends a `WatchWorkoutEvent` to the paired device.
    ///
    /// Uses `sendMessage` for immediate delivery when reachable,
    /// otherwise falls back to `transferUserInfo` for guaranteed delivery.
    /// - Throws: `WatchConnectivityError.sessionNotActivated` if the session is not active.
    public func sendWorkoutEvent(_ event: WatchWorkoutEvent) async throws {
        guard let session, session.activationState == .activated else {
            let eventDescription = String(describing: event)
            Logger.wc.error("sendWorkoutEvent: session not activated — event: \(eventDescription)")
            await WorkoutFileLogger.shared.log("[WC TX] FAILED — session not activated, event=\(eventDescription)")
            throw WatchConnectivityError.sessionNotActivated
        }
        // Log only non-tick events to keep logs readable.
        if case .workoutTick = event { } else {
            let eventDescription = String(describing: event)
            let isReachable = session.isReachable
            Logger.wc.info("sendWorkoutEvent → \(eventDescription)")
            await WorkoutFileLogger.shared.log("[WC TX] \(eventDescription), reachable=\(isReachable)")
        }
        let data = try JSONEncoder().encode(event)
        let message = [Self.messageKey: data]
        if session.isReachable {
            session.sendMessage(message, replyHandler: nil) { error in
                let errorDescription = error.localizedDescription
                let eventDescription = String(describing: event)
                Logger.wc.notice("sendMessage failed (\(errorDescription)), falling back to transferUserInfo — event: \(eventDescription)")
                Task {
                    await WorkoutFileLogger.shared.log("[WC TX] sendMessage FAILED — \(errorDescription), retrying via transferUserInfo, event=\(eventDescription)")
                }
                session.transferUserInfo(message)
            }
        } else {
            if case .workoutTick = event { } else {
                Logger.wc.notice("not reachable — sending via transferUserInfo: \(String(describing: event))")
            }
            session.transferUserInfo(message)
        }
    }

    // MARK: - Publishing Readiness

    /// Publishes the latest training readiness snapshot to the paired Watch.
    ///
    /// - Throws: `WatchConnectivityError.sessionNotActivated` if the session is not active.
    public func publishReadinessSnapshot(_ snapshot: ReadinessSnapshot) async throws {
        guard let session, session.activationState == .activated else {
            Logger.wc.error("publishReadinessSnapshot: session not activated")
            throw WatchConnectivityError.sessionNotActivated
        }
        // An iPhone without a Watch is a normal setup, not a failure.
        guard session.isPaired, session.isWatchAppInstalled else { return }

        let data = try JSONEncoder().encode(snapshot)
        try updateContext(of: session) { context in
            context[WatchContextKey.readinessSnapshot] = data
            // The lock wins on the Watch, so a stale one would hide this score.
            context[WatchContextKey.readinessLocked] = nil
        }
        Logger.wc.info("publishReadinessSnapshot → score \(snapshot.overallScore)")
    }

    /// Tells the paired Watch that readiness needs Pro.
    ///
    /// - Throws: `WatchConnectivityError.sessionNotActivated` if the session is not active.
    public func publishReadinessLocked() async throws {
        guard let session, session.activationState == .activated else {
            Logger.wc.error("publishReadinessLocked: session not activated")
            throw WatchConnectivityError.sessionNotActivated
        }
        guard session.isPaired, session.isWatchAppInstalled else { return }

        try updateContext(of: session) { context in
            context[WatchContextKey.readinessLocked] = true
            context[WatchContextKey.readinessSnapshot] = nil
        }
        Logger.wc.info("publishReadinessLocked")
    }

    /// Tells the paired Watch whether workout logs are to be recorded, and whether they trace every reading.
    ///
    /// - Throws: `WatchConnectivityError.sessionNotActivated` if the session is not active.
    public func publishWorkoutLogRecording(_ isEnabled: Bool) async throws {
        guard let session, session.activationState == .activated else {
            Logger.wc.error("publishWorkoutLogRecording: session not activated")
            throw WatchConnectivityError.sessionNotActivated
        }
        guard session.isPaired, session.isWatchAppInstalled else { return }

        try updateContext(of: session) { context in
            context[WatchContextKey.workoutLogRecording] = isEnabled
            context[WatchContextKey.workoutLogVerbose] = WorkoutLogStore.isVerboseEnabled
        }
        Logger.wc.info("publishWorkoutLogRecording → \(isEnabled), verbose \(WorkoutLogStore.isVerboseEnabled)")
    }

    /// Tells the paired Watch who the athlete is, so a workout started there can join a class on its own.
    ///
    /// - Throws: `WatchConnectivityError.sessionNotActivated` if the session is not active.
    public func publishAthlete(nick: String?, deviceID: String?, maxHeartRate: Int?) async throws {
        guard let session, session.activationState == .activated else {
            Logger.wc.error("publishAthlete: session not activated")
            throw WatchConnectivityError.sessionNotActivated
        }
        guard session.isPaired, session.isWatchAppInstalled else { return }

        let sent = session.applicationContext
        let isNickSent = nick == nil || sent[WatchContextKey.athleteNick] as? String == nick
        let isDeviceIDSent = deviceID == nil || sent[WatchContextKey.athleteDeviceID] as? String == deviceID
        let isMaxHeartRateSent = maxHeartRate == nil || sent[WatchContextKey.athleteMaxHeartRate] as? Int == maxHeartRate
        guard !(isNickSent && isDeviceIDSent && isMaxHeartRateSent) else { return }

        try updateContext(of: session) { context in
            if let nick { context[WatchContextKey.athleteNick] = nick }
            if let deviceID { context[WatchContextKey.athleteDeviceID] = deviceID }
            if let maxHeartRate { context[WatchContextKey.athleteMaxHeartRate] = maxHeartRate }
        }
        Logger.wc.info("publishAthlete → nick \(nick != nil), deviceID \(deviceID != nil), maxHR \(maxHeartRate ?? 0)")
    }

    /// Changes keys in the context already sent; a bare update would drop every other key.
    private func updateContext(
        of session: WCSession,
        _ change: (inout [String: Any]) -> Void
    ) throws {
        // Two publishers can run at once; unguarded, the later write would drop the other's key.
        try contextLock.withLock {
            var context = session.applicationContext
            change(&context)
            try session.updateApplicationContext(context)
        }
    }
}
