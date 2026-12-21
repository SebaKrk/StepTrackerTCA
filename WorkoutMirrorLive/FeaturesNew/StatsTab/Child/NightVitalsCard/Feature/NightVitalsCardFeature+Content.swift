//
//  NightVitalsCardFeature+Content.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import SharedModels

extension NightVitalsCardFeature {

    /// What the card is showing; apart from `ContentState`, so an empty card is not blurred like a locked one.
    enum Content: Equatable {

        /// Waiting for the first answer.
        case loading

        /// Health has not been asked for these types yet.
        case needsAccess

        /// The night has not closed yet.
        case awaitingSleepData

        /// Health has nothing for last night; a denied read looks the same.
        case noData

        /// Last night's readings.
        case ready(NightVitalsSnapshot)

        /// Whether there are readings to open a detail screen for.
        var hasReadings: Bool {
            if case .ready = self { return true }
            return false
        }
    }

}
