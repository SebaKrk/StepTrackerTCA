//
//  NicknamePromptFeature+State.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import ComposableArchitecture
import Foundation

/// Implementation of `NicknamePromptFeature` state
extension NicknamePromptFeature {

    @ObservableState
    struct State: Equatable {

        // MARK: - Properties

        /// The nickname as typed.
        var nickname: String = ""

        /// Whether the profile is being written right now.
        var isSaving: Bool = false

        /// Message of the last failed save, shown under the field.
        var errorMessage: String?

        // MARK: - Computed

        /// The nickname without surrounding spaces — what gets saved.
        var trimmedNickname: String {
            nickname.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        /// Save is allowed once something is typed and nothing is saving.
        var isSaveEnabled: Bool {
            !trimmedNickname.isEmpty && !isSaving
        }
    }
}
