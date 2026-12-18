//
//  WatchConnectivityClient.swift
//  MyFitnessJournal
//
//  Created by Sebastian Sciuba on 17/09/2025.
//

import ComposableArchitecture
import HealthHub
import OSLog
import SharedModels
import Foundation

/// TCA dependency that bridges features with `WatchConnectivityManager`.
///
/// Provides a composable interface for managing the WatchConnectivity session,
/// sending workout events to Apple Watch, and receiving heart rate readings back.
public struct WatchConnectivityClient: Sendable {

    /// Activates the WatchConnectivity session.
    public var initializeWatchConnectivity: @Sendable () async -> Void

    /// Evaluates and returns the current connection status.
    public var checkWatchStatus: @Sendable () async -> WatchConnectivityStatus

    /// Deactivates the WatchConnectivity session.
    public var stopWatchConnectivity: @Sendable () async -> Void

    /// Sends a workout event to the paired Apple Watch.
    ///
    /// Uses `sendMessage` when reachable, falls back to `transferUserInfo`.
    public var sendWorkoutEvent: @Sendable (WatchWorkoutEvent) async -> Void

    /// A stream of incoming workout events received from the paired Apple Watch.
    ///
    /// Yields `WatchWorkoutEvent` values — primarily `.workoutSaved(uuid)` after Watch
    /// completes `finishWorkout()`. HR readings flow via HealthKit mirroring, NOT WC.
    public var incomingEventStream: @Sendable () -> AsyncStream<WatchWorkoutEvent>

    /// Tells the paired Apple Watch whether workout logs are to be recorded.
    public var publishWorkoutLogRecording: @Sendable (Bool) async -> Void

    /// Tells the paired Apple Watch the athlete's nick, device id and max heart rate, read from where the iPhone keeps them.
    public var publishAthlete: @Sendable () async -> Void
}

// MARK: - Dependency Registration

public enum WatchConnectivityClientKey: DependencyKey {

    /// Live implementation backed by `WatchConnectivityManager`.
    public static let liveValue: WatchConnectivityClient = {
        
        @Dependency(\.watchConnectivityManager) var watchManager

        return WatchConnectivityClient(
            initializeWatchConnectivity: {
                print("🍎 WatchConnectivityClient: Initializing WatchConnectivity...")
                await watchManager.initializeWatchConnectivity()
            },
            checkWatchStatus: {
                print("🍎 WatchConnectivityClient: Checking watch status...")
                return await watchManager.checkConnectionStatus()
            },
            stopWatchConnectivity: {
                await watchManager.stopWatchConnectivity()
            },
            sendWorkoutEvent: { event in
                try? await watchManager.sendWorkoutEvent(event)
            },
            incomingEventStream: {
                watchManager.incomingWorkoutEventStream
            },
            publishWorkoutLogRecording: { isEnabled in
                do {
                    try await watchManager.publishWorkoutLogRecording(isEnabled)
                } catch {
                    // Not fatal: the choice is published again on the next launch.
                    Logger.wc.error("publishWorkoutLogRecording failed: \(error.localizedDescription)")
                }
            },
            publishAthlete: {
                @Dependency(\.userProfileClient) var userProfileClient
                @Dependency(\.personalDataClient) var personalDataClient
                @Dependency(\.maxHeartRateClient) var maxHeartRateClient
                @Dependency(\.defaultAppStorage) var appStorage
                @Dependency(\.uuid) var uuid

                // A default is never written by itself; saving it once keeps both devices on one id across launches.
                @Shared(.appStorage("joinLiveClassDeviceID")) var deviceID: String = uuid().uuidString
                if appStorage.string(forKey: "joinLiveClassDeviceID") == nil {
                    let generatedDeviceID = deviceID
                    $deviceID.withLock { $0 = generatedDeviceID }
                }

                // Only the nickname is shared; an empty one clears an older name or "Athlete-XXX" kept on the Watch,
                // but a failed read sends nothing, so a good nickname is never wiped by a database error.
                let nick: String?
                do {
                    nick = try await userProfileClient.fetch()?.nickname.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                } catch {
                    Logger.wc.error("publishAthlete: profile read failed — nickname left as is")
                    nick = nil
                }

                // Without an age the iPhone only guesses, so the Watch keeps what it has.
                var maxHeartRate: Int?
                if let age = try? await personalDataClient.getAge() {
                    let sex = (try? await personalDataClient.getBiologicalSex()) ?? .notSet
                    maxHeartRate = Int(maxHeartRateClient.fromAge(age, sex))
                }

                do {
                    try await watchManager.publishAthlete(nick: nick, deviceID: deviceID, maxHeartRate: maxHeartRate)
                } catch {
                    // Not fatal: the values are published again on the next launch.
                    Logger.wc.error("publishAthlete failed: \(error.localizedDescription)")
                }
            }
        )
    }()
}

// MARK: - DependencyValues

public extension DependencyValues {
    var watchConnectivityClient: WatchConnectivityClient {
        get { self[WatchConnectivityClientKey.self] }
        set { self[WatchConnectivityClientKey.self] = newValue }
    }
}
