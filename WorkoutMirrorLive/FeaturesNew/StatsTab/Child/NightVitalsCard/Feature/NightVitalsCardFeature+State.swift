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

        /// Whether the readings on the card are being read again because the user asked.
        var isRefreshing = false

        /// The detail screen, while it is pushed.
        @Presents var destination: Destination.State?

        /// Whether the card is still waiting for its first answer.
        var isAwaitingFirstAnswer: Bool {
            if case .loading = content { return true }
            return false
        }

        /// Whether the card shimmers: before its first answer and while the user's refresh runs.
        var isLoading: Bool {
            isAwaitingFirstAnswer || isRefreshing
        }

        /// Whether the card takes room: while it loads and when it has something to show.
        var isVisible: Bool {
            switch content {
            case .loading, .ready, .needsAccess: return true
            case .awaitingSleepData, .noData: return false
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
