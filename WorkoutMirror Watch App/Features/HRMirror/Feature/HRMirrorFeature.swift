//
//  HRMirrorFeature.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Sciuba on 25/03/2026.
//

import ComposableArchitecture
import HealthKit
import OSLog
import SharedModels
import Foundation

/// Reducer for the HR Mirror screen on Apple Watch.
///
/// The Watch acts as the **primary workout actor** — it owns a `HKWorkoutSession`
/// and mirrors it to the paired iPhone via `startMirroringToCompanionDevice()`.
/// The iPhone receives a mirrored session and displays data; the Watch is
/// the source of truth for HealthKit recording.
///
/// Data flow:
/// 1. `WatchWorkoutSessionClient` starts `HKWorkoutSession` + mirroring on `.start`.
/// 2. `HKLiveWorkoutBuilder` yields live BPM readings, forwarded to iPhone via HealthKit
///    mirroring channel (`sendToRemoteWorkoutSession`) — NOT WatchConnectivity (R2).
/// 3. iPhone sends elapsed-time ticks (`workoutTick`) — Watch uses them as source of truth.
/// 4. On `.stop`, the session is properly ended before the feature scope is torn down.
@Reducer
struct HRMirrorFeature {

    // MARK: - Dependencies

    @Dependency(\.watchWorkoutSessionClient) var watchWorkoutSessionClient
    @Dependency(\.watchConnectivityClientAW) var watchClient
    @Dependency(\.extendedRuntimeClient) var extendedRuntimeClient
    @Dependency(\.watchDeviceClient) var watchDeviceClient
    @Dependency(\.continuousClock) var clock
    @Dependency(\.date.now) var now

    // MARK: - Body

    var body: some Reducer<State, Action> {
        Scope(state: \.roomLink, action: \.roomLink) {
            RoomLinkFeature()
        }
        Reduce { state, action in
            switch action {

            // MARK: - Internal Actions

            case .hrReceived(let bpm):
                state.heartRate = Int(bpm)
                state.heartRateZone = HeartRateZone.zone(bpm: Int(bpm), maxHR: state.maxHeartRate)
                // Credit effort points for the stretch since the previous sample.
                // The date always advances (even for bpm=0 artifacts) so a sensor
                // dropout is never retroactively credited to the next valid zone.
                let sampleDate = now
                // A paused workout earns nothing; every resume clears the date so the pause itself is never credited.
                if let previousSampleDate = state.lastEffortSampleDate, !state.isPaused {
                    state.effortPoints.add(
                        bpm: Int(bpm),
                        duration: sampleDate.timeIntervalSince(previousSampleDate),
                        maxHR: state.maxHeartRate
                    )
                }
                state.lastEffortSampleDate = sampleDate
                var sensorResumedLog: Effect<Action> = .none
                if bpm > 0 {
                    if state.isHeartRateStale, let lastReading = state.lastSensorReadingDate {
                        let silentSeconds = Int(sampleDate.timeIntervalSince(lastReading))
                        sensorResumedLog = .run { _ in
                            await WorkoutFileLogger.shared.log("[Sensor] resumed after \(silentSeconds)s of silence")
                        }
                    }
                    state.lastSensorReadingDate = sampleDate
                    state.isHeartRateStale = false
                }
                // The state above is what the screen renders, so this is the wrist's "shown" moment.
                let shownTrace: Effect<Action> = WorkoutLogStore.isVerboseEnabled
                    ? .run { [bpm, sampleDate] _ in HeartRateTrace.record(stage: "ui", bpm: bpm, at: sampleDate) }
                    : .none
                let zone = state.heartRateZone
                // A zero is a sensor artifact, not a heart at rest; it must not answer the question.
                let pauseReminder: Effect<Action> = bpm > 0 ? judgePause(&state, at: sampleDate) : .none
                // Without a max heart rate nothing was counted here; the iPhone then counts by itself.
                let effortSecondsByZone = state.maxHeartRate > 0 ? state.effortPoints.secondsByZone : nil
                // A zero is a sensor artifact; the room keeps the last real value instead.
                let roomReading: Effect<Action> = bpm > 0 ? forwardRoomReading(state) : .none
                // Watch-primary: send HR via HealthKit's native mirroring channel
                // (sendToRemoteWorkoutSession) instead of WatchConnectivity.
                // iPhone receives it in DefaultTrainingManager.didReceiveDataFromRemoteWorkoutSession.
                return .merge(
                    pauseReminder,
                    sensorResumedLog,
                    roomReading,
                    // Apart from the send, so tracing never delays the reading it measures.
                    shownTrace,
                    .run { [watchWorkoutSessionClient = watchWorkoutSessionClient, bpm, zone, effortSecondsByZone] send in
                        let isDelivered = await watchWorkoutSessionClient.sendHRToRemote(bpm, Date(), effortSecondsByZone)
                        await WorkoutFileLogger.shared.logHRIfNeeded(bpm: bpm)
                        await send(.heartRateSent(isDelivered: isDelivered))
                    }
                )

            case let .heartRateSent(isDelivered):
                if isDelivered {
                    if state.failedPhoneSendCount != 0 { state.failedPhoneSendCount = 0 }
                } else {
                    state.failedPhoneSendCount += 1
                }
                return .none

            case .subSecondTick:
                // The sensor reports every 5 s; this tick is the only clock that notices it went silent.
                var sensorSilentLog: Effect<Action> = .none
                if !state.isHeartRateStale,
                   let lastReading = state.lastSensorReadingDate,
                   now.timeIntervalSince(lastReading) > Self.heartRateStaleSeconds {
                    state.isHeartRateStale = true
                    let thresholdSeconds = Int(Self.heartRateStaleSeconds)
                    sensorSilentLog = .run { _ in
                        await WorkoutFileLogger.shared.log("[Sensor] silent >\(thresholdSeconds)s — no reading from the wrist sensor")
                    }
                }
                guard !state.isPaused else { return sensorSilentLog }
                state.elapsedSeconds += 0.1
                return sensorSilentLog

            case .view(.pauseReminderResumeTapped):
                state.isPauseReminderPresented = false
                // Resumed elsewhere in the meantime: the same action would now pause it again.
                guard state.isPaused else { return .none }
                return .send(.view(.pauseResumeTapped))

            case .view(.pauseReminderDismissed):
                state.isPauseReminderPresented = false
                state.isPauseReminderMuted = true
                return .run { _ in
                    await WorkoutFileLogger.shared.log("[Pause] reminder answered OK — muted for this pause")
                }

            // MARK: - iPhone Events

            case .workoutPaused:
                // An echo of a pause already known must not restart the wait or undo an OK.
                let wasPaused = state.isPaused
                state.isPaused = true
                if !wasPaused { beginPauseWatch(&state) }
                return .merge(
                    .cancel(id: HRMirrorCancelID.subSecondTimer),
                    .run { _ in await WorkoutFileLogger.shared.log("PAUSED") }
                )

            case .workoutResumed(let elapsed):
                state.elapsedSeconds = elapsed
                state.isPaused = false
                state.lastEffortSampleDate = nil
                endPauseWatch(&state)
                return .merge(
                    .run { _ in await WorkoutFileLogger.shared.log("RESUMED") },
                    .run { [clock] send in
                        for await _ in clock.timer(interval: .milliseconds(100)) {
                            await send(.subSecondTick)
                        }
                    }
                    .cancellable(id: HRMirrorCancelID.subSecondTimer, cancelInFlight: true)
                )

            case .workoutTick(let elapsed):
                // A tick that arrived proves the iPhone is in reach, even while the sensor is silent.
                if state.failedPhoneSendCount != 0 { state.failedPhoneSendCount = 0 }
                // iPhone is source of truth — reset to exact value each second.
                state.elapsedSeconds = elapsed
                return .none

            case .sessionStateChanged(let sessionState):
                // HealthKit propagated a pause/resume from iPhone's mirrored session.
                // Mirror the state so Watch UI (isPaused, subSecondTimer) stays in sync.
                let isPausedSnapshot = state.isPaused
                Logger.hrMirror.info("sessionStateChanged → \(sessionState.rawValue), isPaused was: \(isPausedSnapshot)")
                switch sessionState {
                case .paused:
                    let wasPaused = state.isPaused
                    state.isPaused = true
                    if !wasPaused { beginPauseWatch(&state) }
                    return .merge(
                        .cancel(id: HRMirrorCancelID.subSecondTimer),
                        .run { _ in await WorkoutFileLogger.shared.log("PAUSED (HealthKit)") }
                    )
                case .running:
                    guard state.isPaused else {
                        Logger.hrMirror.debug("sessionStateChanged .running — already running, skipping timer restart")
                        return .none
                    }
                    state.isPaused = false
                    state.lastEffortSampleDate = nil
                    endPauseWatch(&state)
                    return .merge(
                        .run { _ in await WorkoutFileLogger.shared.log("RESUMED (HealthKit)") },
                        .run { [clock] send in
                            for await _ in clock.timer(interval: .milliseconds(100)) {
                                await send(.subSecondTick)
                            }
                        }
                        .cancellable(id: HRMirrorCancelID.subSecondTimer, cancelInFlight: true)
                    )
                default:
                    return .none
                }

            // MARK: - View Actions

            case .view(.pauseResumeTapped):
                // Watch-primary: pause/resume the HKWorkoutSession directly.
                // HealthKit mirroring propagates the state change to iPhone automatically —
                // no WatchConnectivity events needed.
                //
                // Timer management must happen HERE, not only in sessionStateChanged.
                // Reason: view action toggles isPaused synchronously; by the time
                // sessionStateChanged(.running) fires, isPaused is already false
                // so its guard would skip the timer restart.
                let isResuming = state.isPaused  // true means we're about to resume
                state.isPaused.toggle()
                if isResuming {
                    state.lastEffortSampleDate = nil
                    endPauseWatch(&state)
                    return .merge(
                        .run { _ in await WorkoutFileLogger.shared.log("RESUMED (Watch tap)") },
                        .run { [watchWorkoutSessionClient = watchWorkoutSessionClient] _ in
                            await watchWorkoutSessionClient.togglePause()
                        },
                        .run { [clock] send in
                            for await _ in clock.timer(interval: .milliseconds(100)) {
                                await send(.subSecondTick)
                            }
                        }
                        .cancellable(id: HRMirrorCancelID.subSecondTimer, cancelInFlight: true)
                    )
                } else {
                    beginPauseWatch(&state)
                    return .merge(
                        .run { _ in await WorkoutFileLogger.shared.log("PAUSED (Watch tap)") },
                        .cancel(id: HRMirrorCancelID.subSecondTimer),
                        .run { [watchWorkoutSessionClient = watchWorkoutSessionClient] _ in
                            await watchWorkoutSessionClient.togglePause()
                        }
                    )
                }

            case .hideTabIndicator:
                state.showTabIndicator = false
                return .none

            case .batteryLevelChecked(let level):
                // Integer percent comparison: the device reports Float steps of 0.01,
                // and `Double(Float(0.05)) <= 0.05` is FALSE — a raw comparison would
                // silently move the threshold to 4%. Post-workout guard: a poll result
                // already in flight when `.stop` lands must not warn over "Saving…".
                guard Int((level * 100).rounded()) <= 5,
                      !state.didShowLowBatteryWarning,
                      !state.isSaving, state.summaryPhase == .hidden
                else { return .none }
                state.didShowLowBatteryWarning = true
                state.isLowBatteryWarningPresented = true
                return .run { [watchDeviceClient = watchDeviceClient] _ in
                    await watchDeviceClient.playWarningHaptic()
                    await WorkoutFileLogger.shared.log("[Battery] ≤5% — low-battery warning shown")
                }

            case .view(.lowBatteryDismissed):
                state.isLowBatteryWarningPresented = false
                return .none

            case .view(.lowBatteryEndWorkoutTapped):
                Logger.hrMirror.info("low-battery warning — user chose End workout")
                state.isLowBatteryWarningPresented = false
                return .merge(
                    .run { _ in await WorkoutFileLogger.shared.log("[UserAction] low-battery warning — End workout tapped") },
                    .send(.stop)
                )

            case .view(.screenTapped):
                state.showTabIndicator = true
                return .run { send in
                    try? await Task.sleep(for: .seconds(3))
                    await send(.hideTabIndicator)
                }
                .cancellable(id: HRMirrorCancelID.tabIndicatorTimer, cancelInFlight: true)

            case .view(.tabSelected(let tab)):
                Logger.hrMirror.info("tab selected → \(String(describing: tab))")
                state.selectedTab = tab
                return .none

            case .view(.stopLongPressConfirmed):
                Logger.hrMirror.info("Stop confirmed via long-press on Watch")
                return .merge(
                    .run { _ in await WorkoutFileLogger.shared.log("[UserAction] Stop long-press confirmed on Watch") },
                    .send(.stop)
                )

            // MARK: - Lifecycle

            case .start:
                let activityType = state.activityType
                let locationType = state.locationType
                // Show countdown overlay immediately so user never sees the workout view
                // with stopwatch=00:00 before iPhone's countdownStart event arrives.
                state.isCountingDown = true
                state.countdownRemaining = 3
                // A code chosen in the setup joins the class by itself, alongside the workout start.
                var joinRoom: Effect<Action> = .none
                if let joinCode = state.roomLink.joinCode {
                    joinRoom = .send(.roomLink(.joinRequested(code: joinCode)))
                }
                return .merge(
                    joinRoom,
                    .run { [activityType] _ in
                        await WorkoutFileLogger.shared.reset()
                        await WorkoutFileLogger.shared.log("STARTED — activityType: \(activityType.rawValue)")
                    },
                    .run { [clock] send in
                        for await _ in clock.timer(interval: .seconds(1)) {
                            await send(.countdownTick)
                        }
                    }
                    .cancellable(id: HRMirrorCancelID.countdown, cancelInFlight: true),
                    .run { [extendedRuntimeClient = extendedRuntimeClient] _ in
                        await extendedRuntimeClient.start()
                    },
                    // Start HealthKit session immediately — HR readings accumulate
                    // while iPhone finishes its countdown.
                    .run { [watchWorkoutSessionClient = watchWorkoutSessionClient, activityType, locationType] send in
                        for await bpm in await watchWorkoutSessionClient.startSession(activityType, locationType) {
                            await send(.hrReceived(bpm))
                        }
                    }
                    .cancellable(id: HRMirrorCancelID.hrQuery),
                    // Listen for pause/resume propagated from iPhone via HealthKit mirroring.
                    .run { [watchWorkoutSessionClient = watchWorkoutSessionClient] send in
                        for await state in watchWorkoutSessionClient.sessionStateStream() {
                            await send(.sessionStateChanged(state))
                        }
                    }
                    .cancellable(id: HRMirrorCancelID.sessionStateStream),
                    // Defensive timer start — don't rely on `.countdownFinished` from iPhone.
                    // If WC delivery drops that event (AsyncStream race / queue latency on
                    // unreachable iPhone), timer would never start, leaving UI frozen at
                    // 00:00 even though HK session is running. `.countdownFinished` will
                    // restart this same cancellable ID — no duplicate timer.
                    .run { [clock] send in
                        for await _ in clock.timer(interval: .milliseconds(100)) {
                            await send(.subSecondTick)
                        }
                    }
                    .cancellable(id: HRMirrorCancelID.subSecondTimer, cancelInFlight: true),
                    .run { send in
                        try? await Task.sleep(for: .seconds(3))
                        await send(.hideTabIndicator)
                    }
                    .cancellable(id: HRMirrorCancelID.tabIndicatorTimer),
                    // Battery poll: one cheap read per minute. watchOS has no low-battery
                    // callback, and at ≤5% ending now is the only GUARANTEED save —
                    // post-power-death recovery is best-effort (undocumented by Apple).
                    // Sleep FIRST so the warning can never present over the countdown.
                    .run { [watchDeviceClient = watchDeviceClient, clock] send in
                        while !Task.isCancelled {
                            try await clock.sleep(for: .seconds(60))
                            if let level = await watchDeviceClient.batteryLevel() {
                                await send(.batteryLevelChecked(level))
                            }
                        }
                    }
                    .cancellable(id: HRMirrorCancelID.batteryMonitor)
                )

            // Received from iPhone via WatchConnectivity — restarts elapsed-time timer
            // (defensive: timer already started in `.start`, but cancelInFlight ensures
            // a single fresh ticker after countdown signal). Preparing overlay stays
            // until first hrReceived (real sensor data).
            case .countdownStart:
                // Watch already starts its countdown in `.start` handler (sec 0, before WC
                // event arrives). If already counting, ignore — resetting here would visibly
                // jump back from 2 to 3, looking like "the countdown restarted itself".
                guard !state.isCountingDown else {
                    return .run { _ in await WorkoutFileLogger.shared.log("[Lifecycle] countdownStart received — already counting, ignored") }
                }
                state.isCountingDown = true
                state.countdownRemaining = 3
                return .merge(
                    .run { _ in await WorkoutFileLogger.shared.log("[Lifecycle] countdownStart received") },
                    .run { [clock] send in
                        for await _ in clock.timer(interval: .seconds(1)) {
                            await send(.countdownTick)
                        }
                    }
                    .cancellable(id: HRMirrorCancelID.countdown, cancelInFlight: true)
                )

            case .countdownTick:
                state.countdownRemaining -= 1
                guard state.countdownRemaining <= 0 else { return .none }
                state.isCountingDown = false
                return .cancel(id: HRMirrorCancelID.countdown)

            case .countdownFinished:
                // Defensive: clear overlay even if local ticker hasn't reached zero yet.
                state.isCountingDown = false
                return .merge(
                    .run { _ in await WorkoutFileLogger.shared.log("[Lifecycle] countdownFinished received") },
                    .cancel(id: HRMirrorCancelID.countdown),
                    .run { [clock] send in
                        for await _ in clock.timer(interval: .milliseconds(100)) {
                            await send(.subSecondTick)
                        }
                    }
                    .cancellable(id: HRMirrorCancelID.subSecondTimer, cancelInFlight: true)
                )

            case .stop:
                // Idempotency guard: `.workoutEnded` can arrive DUPLICATED (the wrapper's
                // timeout-retry re-sends even though the first delivery may have arrived) or
                // race with the long-press. A second pass re-enabled "Saving…",
                // consumed the already-consumed values (nil) and REPLACED the real summary
                // with the "unavailable" fallback.
                guard !state.isSaving, state.summaryPhase == .hidden else {
                    return .run { _ in
                        await WorkoutFileLogger.shared.log("[End] duplicate .stop ignored (already saving/summarized)")
                    }
                }
                state.isSaving = true
                state.isLowBatteryWarningPresented = false
                endPauseWatch(&state)
                return .merge(
                    // First, so the goodbye reaches the room long before this feature is torn down.
                    .send(.roomLink(.workoutEnded)),
                    .cancel(id: HRMirrorCancelID.hrQuery),
                    .cancel(id: HRMirrorCancelID.subSecondTimer),
                    .cancel(id: HRMirrorCancelID.countdown),
                    .cancel(id: HRMirrorCancelID.tabIndicatorTimer),
                    .cancel(id: HRMirrorCancelID.sessionStateStream),
                    .cancel(id: HRMirrorCancelID.batteryMonitor),
                    .run { [watchWorkoutSessionClient = watchWorkoutSessionClient,
                            watchClient = watchClient, clock] send in
                        let savingStart = ContinuousClock.now
                        await WorkoutFileLogger.shared.log("STOPPED — ending HealthKit session")
                        await watchWorkoutSessionClient.endSession()

                        // UUID and summary are consumed TOGETHER, after a shared retry window —
                        // the save may be done by an asynchronous safety-net (`.ended`), and the UUID
                        // drives the whole plan-link/badge on the iPhone. Previously the retry covered
                        // only the summary: the Watch showed "saved" while `.workoutSaved`
                        // silently never went out.
                        var uuid = await watchWorkoutSessionClient.consumeLastSavedWorkoutUUID()
                        var summary = await watchWorkoutSessionClient.consumeLastSavedWorkoutSummary()
                        if uuid == nil || summary == nil {
                            try? await clock.sleep(for: .seconds(1))
                            if uuid == nil {
                                uuid = await watchWorkoutSessionClient.consumeLastSavedWorkoutUUID()
                            }
                            if summary == nil {
                                summary = await watchWorkoutSessionClient.consumeLastSavedWorkoutSummary()
                            }
                        }

                        if let uuid {
                            await WorkoutFileLogger.shared.log("NOTIFY — sending .workoutSaved(uuid=\(uuid.uuidString)) to iPhone")
                            await watchClient.sendWorkoutEvent(.workoutSaved(workoutUUID: uuid))
                        } else {
                            await WorkoutFileLogger.shared.log("NOTIFY — .workoutSaved skipped (no UUID after retry, save likely failed)")
                        }
                        // Ensure "Saving…" overlay is visible for at least 1.5s
                        let elapsed = ContinuousClock.now - savingStart
                        if elapsed < .seconds(1.5) {
                            try? await clock.sleep(for: .seconds(1.5) - elapsed)
                        }
                        // Before the summary action: a deferred next workout starts on it, and its file must not be sealed here.
                        await WorkoutFileLogger.shared.log("SUMMARY (Watch) — shown (hasData=\(summary != nil))")
                        await WorkoutFileLogger.shared.log("DONE — transferring log to iPhone")
                        await watchClient.transferLogFile()
                        // Watch is the primary session owner — it shows the immediate
                        // summary from finishWorkout(); dismissal happens on Done tap.
                        await send(.savedSummaryLoaded(summary))
                    }
                )

            case .savedSummaryLoaded(let summary):
                state.isSaving = false
                state.summaryPhase = .presented(summary)
                return .none

            case .view(.summaryDoneTapped):
                return .send(.delegate(.didFinishSaving))

            case .delegate:
                return .none

            case .view(.onAppear):
                return .none

            // MARK: - Child Actions

            case .roomLink(.codeEntry(.presented(.delegate(.codeEntered)))):
                // Back to the workout itself, where the room badge reports how the joining goes.
                state.selectedTab = .hr
                return .none

            case .roomLink(.peerEventReceived(.connected)):
                // The room took the Watch in: show the workout, whatever page was open. A later reconnect leaves the page alone.
                guard state.roomLink.phase == .connected else { return .none }
                state.selectedTab = .hr
                return .none

            case .roomLink:
                return .none
            }
        }
        // The room learns a pause or a silent sensor at once, not with the next reading.
        .onChange(of: \.isPaused) { _, _ in
            Reduce { state, _ in
                forwardRoomReading(state)
            }
        }
        .onChange(of: \.isHeartRateStale) { _, _ in
            Reduce { state, _ in
                forwardRoomReading(state)
            }
        }
    }

}

// MARK: - Cancel IDs

/// Cancel identifiers used by `HRMirrorFeature` long-running effects.
///
/// Declared outside the `@Reducer` to avoid `@MainActor` isolation
/// that would prevent conformance to `Sendable` (required by `cancellable(id:)`).
private nonisolated enum HRMirrorCancelID: Hashable, Sendable {

    /// Identifies the `HKLiveWorkoutBuilder` heart rate stream.
    case hrQuery

    /// Identifies the 100 ms sub-second timer for smooth centisecond display.
    case subSecondTimer

    /// Identifies the 3 s auto-hide timer for TabView indicator dots.
    case tabIndicatorTimer

    /// Identifies the 3-2-1 countdown before the workout begins.
    case countdown

    /// Identifies the stream that delivers pause/resume state from the Watch session delegate.
    case sessionStateStream

    /// Identifies the once-a-minute battery level poll.
    case batteryMonitor

}

extension HRMirrorFeature {

    /// Seconds without a sensor reading after which the shown heart rate counts as not live.
    nonisolated static let heartRateStaleSeconds: TimeInterval = 15

    /// Seconds between two haptics while the question stays unanswered.
    nonisolated static let pauseReminderRepeatSeconds: TimeInterval = 120

    /// Hands the current reading to the room link; nothing is sent outside a class or before the first real reading.
    private func forwardRoomReading(_ state: State) -> Effect<Action> {
        guard state.roomLink.isJoinRequested, state.heartRate > 0, !state.isPostWorkout else { return .none }
        return .send(.roomLink(.readingReceived(RoomLinkFeature.Reading(
            heartRate: state.heartRate,
            maxHeartRate: state.maxHeartRate,
            effortPoints: state.effortPoints.points,
            isPaused: state.isPaused,
            isSensorStale: state.isHeartRateStale
        ))))
    }

    /// Starts watching a pause; called once per pause, by whichever way the pause is learned first.
    private func beginPauseWatch(_ state: inout State) {
        // Resume from the Watch works only when the Watch leads the workout; elsewhere the reminder would mislead.
        guard state.leadsWorkout else { return }
        state.isPauseReminderMuted = false
        state.lastPauseReminderDate = nil
        // The zone on screen is the yardstick only when a real, fresh reading stands behind it.
        let isZoneReliable = state.heartRate > 0 && state.maxHeartRate > 0
            && state.lastSensorReadingDate.map { now.timeIntervalSince($0) <= Self.heartRateStaleSeconds } == true
        state.pauseActivity.begin(zone: isZoneReliable ? state.heartRateZone : nil, at: now)
    }

    /// Stops watching and takes the question down; every way out of a pause calls this.
    private func endPauseWatch(_ state: inout State) {
        state.isPauseReminderPresented = false
        state.isPauseReminderMuted = false
        state.lastPauseReminderDate = nil
        state.pauseActivity.end()
    }

    /// Judges one reading taken in a pause and raises, repeats or withdraws the question.
    private func judgePause(_ state: inout State, at date: Date) -> Effect<Action> {
        // Without a max heart rate every reading reads as rest, which would be an answer nobody gave.
        guard state.isPaused, !state.isPostWorkout, !state.isPauseReminderMuted,
              state.maxHeartRate > 0 else { return .none }
        switch state.pauseActivity.observe(zone: state.heartRateZone, at: date) {
        case .undecided:
            return .none
        case .resting:
            // No longer true, so a question left unanswered must not keep asking it.
            if state.isPauseReminderPresented { state.isPauseReminderPresented = false }
            return .none
        case .stillTraining:
            // The question comes back at once; only the haptic is spaced out.
            if !state.isPauseReminderPresented { state.isPauseReminderPresented = true }
            if let lastReminder = state.lastPauseReminderDate,
               date.timeIntervalSince(lastReminder) < Self.pauseReminderRepeatSeconds {
                return .none
            }
            state.lastPauseReminderDate = date
            return .run { [watchDeviceClient = watchDeviceClient] _ in
                await watchDeviceClient.playWarningHaptic()
                await WorkoutFileLogger.shared.log("[Pause] heart rate says still training — reminder shown")
            }
        }
    }
}
