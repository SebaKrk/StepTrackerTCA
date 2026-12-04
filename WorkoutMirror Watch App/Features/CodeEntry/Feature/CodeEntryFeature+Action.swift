//
//  CodeEntryFeature+Action.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture

/// Implementation of `CodeEntryFeature` action.
extension CodeEntryFeature {

    @CasePathable
    enum Action: ViewAction {

        // MARK: - Delegate

        /// Delegate actions sent to the feature that asked for a code.
        case delegate(Delegate)

        @CasePathable
        enum Delegate {

            /// Every digit was typed; carries the whole code.
            case codeEntered(String)

            /// The user backed out without a code.
            case cancelled
        }

        // MARK: - View Actions

        /// Everything the user does on the keypad.
        case view(ViewAction)

        @CasePathable
        enum ViewAction {

            /// Called when the user taps a digit key.
            case digitTapped(Int)

            /// Called when the user taps the delete key.
            case deleteTapped

            /// Called when the user taps the cancel key.
            case cancelTapped
        }
    }
}
