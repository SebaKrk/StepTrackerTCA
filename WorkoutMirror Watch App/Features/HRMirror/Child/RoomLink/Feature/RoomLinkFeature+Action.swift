//
//  RoomLinkFeature+Action.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import SharedModels

/// Implementation of `RoomLinkFeature` action.
extension RoomLinkFeature {

    @CasePathable
    enum Action: ViewAction {

        // MARK: - Internal Actions

        /// Sent by the parent to join the class with this code.
        case joinRequested(code: String)

        /// Sent by the parent for every heart-rate reading, and again when pause or sensor state changes.
        case readingReceived(Reading)

        /// Sent by the parent when the workout stops, before its own teardown.
        case workoutEnded

        /// Delivered for every event of the Bluetooth link.
        case peerEventReceived(PeerEvent)

        /// Fired when the iPad did not come back within the reconnect window.
        case searchTimeoutElapsed

        /// Fired when the search has run long enough to suspect a weak signal.
        case searchHintDelayElapsed

        // MARK: - View Actions

        /// Everything the user does about joining or leaving the class.
        case view(ViewAction)

        @CasePathable
        enum ViewAction {

            /// Called when the user taps Join class on the controls page.
            case joinClassTapped

            /// Called when the user taps Leave class on the controls page.
            case leaveClassTapped

            /// Called when the user chooses to type the refused code again.
            case enterAgainTapped

            /// Called when the user gives up on the class after a refused code.
            case trainAloneTapped
        }

        // MARK: - Child Actions

        /// Delegates to the presented `CodeEntryFeature`.
        case codeEntry(PresentationAction<CodeEntryFeature.Action>)
    }
}
