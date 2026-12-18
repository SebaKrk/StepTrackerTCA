//
//  RoomLinkFeature.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import Foundation
import OSLog
import PeerMirror
import SharedModels

/// Owns the Bluetooth link from the Watch to the coach's iPad during a class.
///
/// The workout runs regardless of this link; the parent only forwards readings
/// and the link decides whether anything is sent.
@Reducer
struct RoomLinkFeature {

    // MARK: - Dependencies

    /// Bluetooth link that carries readings to the coach's iPad.
    @Dependency(\.peerMirrorClient) var peerMirrorClient

    /// The athlete's name, identifier and maximum heart rate kept on the Watch.
    @Dependency(\.watchAthleteClient) var watchAthleteClient

    /// Plays the haptics for a refused code, a long search and a joined class.
    @Dependency(\.watchDeviceClient) var watchDeviceClient

    /// Clock that times the reconnect window.
    @Dependency(\.continuousClock) var clock

    /// Current time, stamped on every reading sent.
    @Dependency(\.date.now) var now

    // MARK: - Reducer

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {

            // MARK: - Internal Actions

            case let .joinRequested(code):
                return join(code: code, state: &state)

            case let .readingReceived(reading):
                state.lastReading = reading
                guard state.phase == .connected,
                      let payload = payload(reading: reading, state: state) else { return .none }
                return .run { [peerMirrorClient] _ in
                    await peerMirrorClient.send(payload)
                }

            case .workoutEnded:
                return leave(&state, reason: "workout ended")

            case let .peerEventReceived(event):
                switch event {
                case .connected, .reconnected:
                    // Only the first registration after a typed code carries the mark; a link that returns by itself must not.
                    guard state.isJoinRequested,
                          let payload = payload(reading: state.lastReading, state: state, isManualJoin: state.isManualJoinPending) else { return .none }
                    Logger.gymRoom.info("[Watch peer] connected — sending registration")
                    let isFirstConnection = state.isManualJoinPending
                    state.phase = .connected
                    state.isManualJoinPending = false
                    state.isSearchRunningLong = false
                    // The host checks the code on the first payload, so one goes out before any reading.
                    return .merge(
                        .cancel(id: RoomLinkCancelID.searchTimeout),
                        .cancel(id: RoomLinkCancelID.searchHint),
                        .run { [peerMirrorClient] _ in
                            await peerMirrorClient.send(payload)
                            await WorkoutFileLogger.shared.log("[Join] connected to the room")
                        },
                        isFirstConnection ? joinedHaptic : .none
                    )

                case .disconnected:
                    // Only a drop from a live link opens a new reconnect window; a failed attempt must not extend it.
                    guard state.phase == .connected else { return .none }
                    Logger.gymRoom.info("[Watch peer] disconnected — searching")
                    state.phase = .searching
                    return .merge(
                        startSearchTimeout,
                        startSearchHint,
                        // A link that dropped this fast proved nothing, so the joined haptic must not follow it.
                        .cancel(id: RoomLinkCancelID.joinConfirmation),
                        .run { _ in
                            await WorkoutFileLogger.shared.log("[Join] room link dropped — searching, readings are not sent until reconnect")
                        }
                    )

                case .classEnded:
                    guard state.isJoinRequested else { return .none }
                    Logger.gymRoom.info("[Watch peer] class ended by the host")
                    reset(&state)
                    return .merge(
                        .cancel(id: RoomLinkCancelID.peerEvents),
                        .cancel(id: RoomLinkCancelID.searchTimeout),
                        .cancel(id: RoomLinkCancelID.searchHint),
                        .cancel(id: RoomLinkCancelID.joinConfirmation),
                        .run { [peerMirrorClient] _ in
                            await peerMirrorClient.stopBrowsing()
                            await WorkoutFileLogger.shared.log("[Join] class ended by the host")
                        }
                    )

                case .sessionRejected:
                    guard state.isJoinRequested else { return .none }
                    Logger.gymRoom.info("[Watch peer] host rejected the join code")
                    state.phase = .rejected
                    state.joinCode = nil
                    state.isSearchRunningLong = false
                    return .merge(
                        .cancel(id: RoomLinkCancelID.peerEvents),
                        .cancel(id: RoomLinkCancelID.searchTimeout),
                        .cancel(id: RoomLinkCancelID.searchHint),
                        .cancel(id: RoomLinkCancelID.joinConfirmation),
                        .run { [peerMirrorClient, watchDeviceClient] _ in
                            await peerMirrorClient.stopBrowsing()
                            await watchDeviceClient.playWarningHaptic()
                            await WorkoutFileLogger.shared.log("[Join] host rejected the join code — stopped")
                        }
                    )

                case .suspended, .recapReceived:
                    return .none
                }

            case .searchTimeoutElapsed:
                // The timer is cancelled on reconnect, but its action may already be on the way.
                guard state.phase == .searching else { return .none }
                Logger.gymRoom.info("[Watch peer] reconnect window elapsed — connection lost")
                state.phase = .connectionLost
                state.joinCode = nil
                state.isSearchRunningLong = false
                return .merge(
                    .cancel(id: RoomLinkCancelID.peerEvents),
                    .cancel(id: RoomLinkCancelID.searchHint),
                    .run { [peerMirrorClient] _ in
                        await peerMirrorClient.stopBrowsing()
                        await WorkoutFileLogger.shared.log("[Join] reconnect window elapsed — connection lost")
                    }
                )

            case .searchHintDelayElapsed:
                // The timer is cancelled on connect, but its action may already be on the way.
                guard state.phase == .searching, !state.isSearchRunningLong else { return .none }
                state.isSearchRunningLong = true
                return .run { [watchDeviceClient] _ in
                    await watchDeviceClient.playWarningHaptic()
                    await WorkoutFileLogger.shared.log("[Join] still searching — asked the athlete to move closer")
                }

            // MARK: - View Actions

            case .view(.joinClassTapped), .view(.enterAgainTapped):
                // Typing a code is pointless while the board would have no name to show.
                guard watchAthleteClient.identity() != nil else { return askForNickname(&state) }
                state.codeEntry = CodeEntryFeature.State()
                return .none

            case .view(.leaveClassTapped):
                return leave(&state, reason: "Leave class tapped")

            case .view(.trainAloneTapped):
                reset(&state)
                return .none

            // MARK: - Child Actions

            case let .codeEntry(.presented(.delegate(.codeEntered(code)))):
                state.codeEntry = nil
                return join(code: code, state: &state)

            case .codeEntry(.presented(.delegate(.cancelled))):
                state.codeEntry = nil
                return .none

            case .codeEntry:
                return .none
            }
        }
        .ifLet(\.$codeEntry, action: \.codeEntry) {
            CodeEntryFeature()
        }
    }
}

// MARK: - Helpers

extension RoomLinkFeature {

    /// How long the Watch keeps looking for the iPad; matches the host's own grace window.
    nonisolated static let searchTimeout: Duration = .seconds(300)

    /// How long a search runs before the Watch suspects a weak signal and asks the athlete to move closer.
    nonisolated static let searchHintDelay: Duration = .seconds(20)

    /// How long the Watch waits for a refused code before it tells the athlete the class is joined.
    nonisolated static let joinConfirmationDelay: Duration = .seconds(2)

    /// Starts the wait before the "move closer" hint, replacing a running one.
    private var startSearchHint: Effect<Action> {
        .run { [clock] send in
            try await clock.sleep(for: Self.searchHintDelay)
            await send(.searchHintDelayElapsed)
        }
        .cancellable(id: RoomLinkCancelID.searchHint, cancelInFlight: true)
    }

    /// Taps the wrist once the class is joined; a refused code arrives first and cancels it.
    private var joinedHaptic: Effect<Action> {
        .run { [clock, watchDeviceClient] _ in
            try await clock.sleep(for: Self.joinConfirmationDelay)
            await watchDeviceClient.playSuccessHaptic()
        }
        .cancellable(id: RoomLinkCancelID.joinConfirmation, cancelInFlight: true)
    }

    /// Starts the reconnect window; entering the search again restarts it.
    private var startSearchTimeout: Effect<Action> {
        .run { [clock] send in
            try await clock.sleep(for: Self.searchTimeout)
            await send(.searchTimeoutElapsed)
        }
        .cancellable(id: RoomLinkCancelID.searchTimeout, cancelInFlight: true)
    }

    /// Starts looking for the iPad with this code, or asks for a nickname on the iPhone when none came yet.
    private func join(code: String, state: inout State) -> Effect<Action> {
        guard let identity = watchAthleteClient.identity() else { return askForNickname(&state) }
        state.joinCode = code
        state.identity = identity
        state.isManualJoinPending = true
        state.phase = .searching
        let nick = identity.nick
        let deviceShort = String(identity.deviceID.uuidString.prefix(8))
        state.isSearchRunningLong = false
        Logger.gymRoom.info("[Watch peer] join requested — searching")
        return .merge(
            .run { [peerMirrorClient] send in
                await WorkoutFileLogger.shared.log("[Join] join requested from the Watch: deviceID=\(deviceShort) code=\(code)")
                // Subscribed before browsing starts, so the first event cannot be missed.
                let events = await peerMirrorClient.peerEventsStream()
                await peerMirrorClient.startBrowsing(nick)
                for await event in events {
                    await send(.peerEventReceived(event))
                }
            }
            .cancellable(id: RoomLinkCancelID.peerEvents, cancelInFlight: true),
            startSearchTimeout,
            startSearchHint
        )
    }

    /// Shows the "set a nickname on iPhone" screen instead of joining; nothing is sent to the iPad.
    private func askForNickname(_ state: inout State) -> Effect<Action> {
        reset(&state)
        state.phase = .needsNickname
        Logger.gymRoom.info("[Watch peer] join refused — no nickname from the iPhone")
        return .run { [watchDeviceClient] _ in
            await watchDeviceClient.playWarningHaptic()
            await WorkoutFileLogger.shared.log("[Join] no nickname on the Watch — asked to set one on the iPhone")
        }
    }

    /// Says goodbye when a class is on, closes the link and returns to idle.
    private func leave(_ state: inout State, reason: String) -> Effect<Action> {
        let goodbye = state.isJoinRequested ? payload(reading: state.lastReading, state: state, isGoodbye: true) : nil
        let wasJoinRequested = state.isJoinRequested
        reset(&state)
        guard wasJoinRequested else { return .none }
        Logger.gymRoom.info("[Watch peer] leaving the class — \(reason)")
        return .merge(
            .cancel(id: RoomLinkCancelID.peerEvents),
            .cancel(id: RoomLinkCancelID.searchTimeout),
            .cancel(id: RoomLinkCancelID.searchHint),
            .cancel(id: RoomLinkCancelID.joinConfirmation),
            .run { [peerMirrorClient] _ in
                if let goodbye {
                    // Suspends until the host confirms the goodbye, so the link is safe to close after it.
                    await peerMirrorClient.send(goodbye)
                }
                await peerMirrorClient.stopBrowsing()
                await WorkoutFileLogger.shared.log("[Join] left the class — \(reason)")
            }
        )
    }

    /// Returns the link to idle, as if no class was ever asked for.
    private func reset(_ state: inout State) {
        state.phase = .idle
        state.joinCode = nil
        state.identity = nil
        state.isManualJoinPending = false
        state.isSearchRunningLong = false
        state.codeEntry = nil
    }

    /// Builds what the iPad receives; `nil` without a code or an identity, so nothing is ever sent outside a join.
    private func payload(reading: Reading?, state: State, isGoodbye: Bool = false, isManualJoin: Bool = false) -> HRSamplePayload? {
        guard let joinCode = state.joinCode, let identity = state.identity else { return nil }
        // A zero is "not known yet"; the board needs a real value to place the athlete in a zone.
        let knownMaxHeartRate = reading.map(\.maxHeartRate).flatMap { $0 > 0 ? $0 : nil }
        return HRSamplePayload(
            deviceID: identity.deviceID,
            sessionToken: JoinCode.placeholderToken,
            nick: identity.nick,
            bpm: isGoodbye ? 0 : reading?.heartRate ?? 0,
            maxHR: knownMaxHeartRate ?? watchAthleteClient.maxHeartRate(),
            timestamp: now,
            endOfClass: isGoodbye,
            effortPoints: reading?.effortPoints,
            isSensorStale: isGoodbye ? nil : reading?.isSensorStale,
            isPaused: isGoodbye ? nil : reading?.isPaused,
            joinCode: joinCode,
            isManualJoin: isManualJoin ? true : nil
        )
    }
}
