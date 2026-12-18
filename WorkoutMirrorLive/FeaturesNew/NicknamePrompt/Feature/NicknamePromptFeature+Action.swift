//
//  NicknamePromptFeature+Action.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import ComposableArchitecture

/// Implementation of `NicknamePromptFeature` action
extension NicknamePromptFeature {

    @CasePathable
    enum Action: ViewAction {

        case view(View)

        // MARK: - Actions

        /// The nickname was written to the profile.
        case saved(String)

        /// Writing the profile failed; carries the message to show.
        case failed(String)

        /// Messages for the parent.
        case delegate(Delegate)

        // MARK: - View Actions

        @CasePathable
        enum View {

            /// Action triggered when the nickname field changes.
            case nicknameChanged(String)

            /// Action triggered when the save button is tapped.
            case saveTapped

            /// Action triggered when the cancel button is tapped.
            case cancelTapped
        }

        // MARK: - Delegate

        @CasePathable
        enum Delegate {

            /// The nickname is stored; the sheet is closing.
            case saved(String)
        }
    }
}
