//
//  ProfileStepView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import ComposableArchitecture
import SwiftUI

/// Last screen of the onboarding: the name form.
struct ProfileStepView: View {

    // MARK: - Properties

    /// First name as typed.
    @Binding var name: String

    /// Last name as typed, optional.
    @Binding var surname: String

    /// The name other people will see.
    @Binding var nickname: String

    /// Which field has the keyboard, kept in the store.
    @Binding var focus: OnboardingFeature.State.Field?

    /// Whether the profile is being written right now.
    let isSaving: Bool

    /// Whether a name and a nickname are filled in, so the profile can be saved.
    let canContinue: Bool

    /// Called when the start button is tapped.
    let onContinue: () -> Void

    /// Called when the skip button is tapped; the profile is saved without names.
    let onSkip: () -> Void

    /// SwiftUI's own focus tracker, bound to `focus`.
    @FocusState private var focused: OnboardingFeature.State.Field?

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                OnboardingHeadlineView(
                    eyebrow: nil,
                    title: titleText,
                    message: footerText,
                    tip: nil
                )

                fieldsView
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 24)
            .frame(maxWidth: OnboardingLayout.maxContentWidth)
        }
        .scrollDismissesKeyboard(.interactively)
        .bind($focus, to: $focused)
        .safeAreaBar(edge: .top) {
            OnboardingTopBarView(step: .profile, onBack: nil, onSkip: onSkip)
        }
        .safeAreaBar(edge: .bottom) {
            OnboardingBottomBarView(
                title: continueTitle,
                isLoading: isSaving,
                isEnabled: canContinue,
                onTap: onContinue
            )
        }
        .background(OnboardingBackgroundView())
    }

    // MARK: - SubView

    /// The three fields on one card, separated by thin lines.
    private var fieldsView: some View {
        VStack(spacing: 0) {
            nameField
            Divider()
            surnameField
            Divider()
            nicknameField
        }
        .padding(.horizontal, 16)
        .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    /// First name; required.
    private var nameField: some View {
        TextField(namePlaceholder, text: $name)
            .focused($focused, equals: .name)
            .textContentType(.givenName)
            .autocorrectionDisabled()
            .frame(minHeight: 50)
            .contentShape(Rectangle())
            .simultaneousGesture(TapGesture().onEnded { focus = .name })
    }

    /// Last name; optional.
    private var surnameField: some View {
        TextField(surnamePlaceholder, text: $surname)
            .focused($focused, equals: .surname)
            .textContentType(.familyName)
            .autocorrectionDisabled()
            .frame(minHeight: 50)
            .contentShape(Rectangle())
            .simultaneousGesture(TapGesture().onEnded { focus = .surname })
    }

    /// The name shown to the group; required.
    private var nicknameField: some View {
        TextField(nicknamePlaceholder, text: $nickname)
            .focused($focused, equals: .nickname)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .frame(minHeight: 50)
            .contentShape(Rectangle())
            .simultaneousGesture(TapGesture().onEnded { focus = .nickname })
    }

    // MARK: - Text

    /// Title of the screen.
    private var titleText: String {
        String(localized: "How should others see you?")
    }

    /// Says where each field ends up: the nickname is shared, the rest stays on the phone.
    private var footerText: String {
        String(localized: "People in your groups and the coach in the gym see your nickname. Your name and surname stay on this device.")
    }

    /// Not the existing "Name" key, which is translated as the name of a thing.
    private var namePlaceholder: String {
        String(localized: "First name")
    }

    /// Placeholder of the optional surname field.
    private var surnamePlaceholder: String {
        String(localized: "Surname (optional)")
    }

    /// Placeholder of the nickname field.
    private var nicknamePlaceholder: String {
        String(localized: "Nickname")
    }

    /// Label of the button that saves the profile.
    private var continueTitle: String {
        String(localized: "Let's start")
    }
}

// MARK: - Preview

#Preview {
    ProfileStepView(
        name: .constant("Ola"),
        surname: .constant(""),
        nickname: .constant("Ola"),
        focus: .constant(nil),
        isSaving: false,
        canContinue: true,
        onContinue: {},
        onSkip: {}
    )
    .preferredColorScheme(.dark)
}
