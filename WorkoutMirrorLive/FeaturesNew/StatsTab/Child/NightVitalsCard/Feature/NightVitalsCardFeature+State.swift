//
//  NightVitalsCardFeature+State.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// Implementation of `NightVitalsCardFeature` state
extension NightVitalsCardFeature {

    @ObservableState
    struct State {

        // MARK: - Properties

        /// The user's subscription tier, which decides whether the card is locked.
        @Shared(.appStorage(.subscriptionTier))
        var subscriptionTier: SubscriptionTier = .basic

        /// What the card shows right now.
        var content: Content = .loading

        /// When the readings on the card were read; `nil` while it shows none or they are out of date.
        var loadedAt: Date?

        /// The detail screen, while it is pushed.
        @Presents var destination: Destination.State?

        /// Whether the card is still waiting for its first answer.
        var isLoading: Bool {
            if case .loading = content { return true }
            return false
        }

        /// Whether the card has something to show; until it does it takes no room.
        var isVisible: Bool {
            switch content {
            case .ready, .needsAccess: return true
            case .loading, .awaitingSleepData, .noData: return false
            }
        }

        /// Whether the card has readings to open a detail screen for.
        var hasDetails: Bool {
            content.hasReadings
        }

        /// Whether the card needs Pro to be seen.
        var isLocked: Bool {
            !subscriptionTier.opens(.healthCards)
        }

        /// What the Pro overlay is told; only the lock is its business, the rest is drawn on the card.
        var overlayState: ContentState {
            .ready(subscriptionTier)
        }
    }

}
