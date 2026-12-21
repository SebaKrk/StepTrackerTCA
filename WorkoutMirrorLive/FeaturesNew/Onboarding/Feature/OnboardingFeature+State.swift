//
//  OnboardingFeature+State.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 14/11/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// Implementation of `OnboardingFeature` state
extension OnboardingFeature {

    @ObservableState
    struct State: Equatable {

        // MARK: - Properties

        /// First name as typed.
        var name: String = ""

        /// Last name as typed, optional — nothing in the app requires it.
        var surname: String = ""

        /// The name other people will see.
        var nickname: String = ""

        /// The field that has the keyboard, so a tap on its row can give it focus.
        var focus: Field?

        /// Whether the person has touched the nickname field themselves.
        ///
        /// Once they have, typing in the name fields stops overwriting it —
        /// a proposal that fights back while you correct a typo is worse than
        /// no proposal at all.
        var hasEditedNickname: Bool = false

        /// Whether the profile is being written right now.
        var isSaving: Bool = false

        /// Which screen of the flow is showing.
        var step: Step = .welcome

        /// Whether the Health permission request is open right now.
        var isRequestingHealth: Bool = false

        /// The profile already on this device, when there is one.
        ///
        /// A half-filled profile from an earlier build is completed in place.
        /// Writing a fresh row instead would leave the old one behind, and
        /// `fetch()` returns whichever was touched last.
        var existing: UserProfile?

        // MARK: - Lifecycle

        init(existing: UserProfile? = nil) {
            self.existing = existing
            self.name = existing?.name ?? ""
            self.surname = existing?.surname ?? ""
            self.nickname = existing?.nickname ?? ""
            self.hasEditedNickname = !(existing?.nickname ?? "").isEmpty
        }

        // MARK: - Computed

        /// A name and a nickname are enough; the surname is not required.
        var canContinue: Bool {
            !isSaving
                && !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && !nickname.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }

        // MARK: - Step

        /// The screens of the flow, in the order they appear.
        enum Step: Int, Equatable, CaseIterable {

            /// The app in one line, with its logo.
            case welcome

            /// The morning readiness score.
            case readiness

            /// The board photo that becomes a journal entry.
            case scan

            /// The reminder to enter the records the person already knows.
            case records

            /// Why the app asks for Health access, shown right before the system sheet.
            case health

            /// The name form.
            case profile
        }

        // MARK: - Field

        /// The text fields of the name form.
        nonisolated enum Field: Hashable, Sendable {

            /// First name.
            case name

            /// Last name.
            case surname

            /// The name shown to the group.
            case nickname
        }
    }
}
