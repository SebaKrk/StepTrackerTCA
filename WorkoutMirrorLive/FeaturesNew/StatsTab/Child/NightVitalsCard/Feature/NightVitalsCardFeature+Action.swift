//
//  NightVitalsCardFeature+Action.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import ComposableArchitecture

/// Implementation of `NightVitalsCardFeature` action
extension NightVitalsCardFeature {

    @CasePathable
    enum Action: ViewAction {

        // MARK: - Actions

        /// Reads again only when the readings are out of date; sent when Health data changes in the background.
        case refreshIfStale

        // MARK: - Internal Actions

        /// Actions the feature sends to itself.
        case `internal`(Internal)

        enum Internal {

            /// Reads last night's vitals and shows what came back.
            case load

            /// Shows what a read came back with.
            case contentLoaded(Content)

            /// Handles a read that threw.
            case loadFailed
        }

        // MARK: - View Actions

        /// Actions sent from the view.
        case view(View)

        enum View {

            /// Action triggered when the user pulls to refresh, or when the parent first shows the card.
            case refresh

            /// Action triggered when the user taps the card's title to see the details.
            case showDetailsButtonTapped

            /// Action triggered when the user taps the button that asks for Health access.
            case grantAccessButtonTapped

            /// Action triggered when the unlock button on the locked card is tapped.
            case unlockButtonTapped
        }

        // MARK: - Destination

        /// Actions of the screen the card pushes.
        case destination(PresentationAction<Destination.Action>)

        // MARK: - Delegate Action

        /// Actions the parent reacts to.
        case delegate(Delegate)

        enum Delegate {

            /// Asks the parent to present the offer of Pro.
            case unlockRequested
        }
    }

}
