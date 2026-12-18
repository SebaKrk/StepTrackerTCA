//
//  WatchAthleteClient.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture

/// TCA dependency for what the Watch remembers about its athlete.
struct WatchAthleteClient: Sendable {

    /// The athlete's name and identifier on the class board; `nil` until the iPhone has sent a nickname.
    var identity: @Sendable () -> AthleteIdentity?

    /// The last maximum heart rate the Watch learned, or the fallback.
    var maxHeartRate: @Sendable () -> Int

    /// Remembers a maximum heart rate sent by the iPhone.
    var saveMaxHeartRate: @Sendable (Int) -> Void
}

// MARK: - Dependency

extension DependencyValues {

    /// What the Watch remembers about its athlete.
    var watchAthleteClient: WatchAthleteClient {
        get { self[WatchAthleteClientKey.self] }
        set { self[WatchAthleteClientKey.self] = newValue }
    }
}

private enum WatchAthleteClientKey: DependencyKey {

    /// Reads and writes the values kept on the Watch itself.
    static let liveValue = WatchAthleteClient(
        identity: {
            WatchAthleteStore.identity()
        },
        maxHeartRate: {
            WatchAthleteStore.maxHeartRate()
        },
        saveMaxHeartRate: { maxHeartRate in
            WatchAthleteStore.saveMaxHeartRate(maxHeartRate)
        }
    )
}
