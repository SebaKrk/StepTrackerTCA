//
//  NicknamePromptView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import ComposableArchitecture
import SwiftUI

/// Sheet that asks for the nickname before a group or the gym first shows it.
@ViewAction(for: NicknamePromptFeature.self)
struct NicknamePromptView: View {

    // MARK: - Properties

    /// The store that drives the sheet.
    @Bindable var store: StoreOf<NicknamePromptFeature>

    // MARK: - Body

    var body: some View {
        NavigationStack {
            Form {
                nicknameSection
                errorSection
            }
            .animation(.default, value: store.errorMessage)
            .navigationTitle(titleText)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    cancelButton
                }
                ToolbarItem(placement: .confirmationAction) {
                    saveButton
                }
            }
        }
        .interactiveDismissDisabled(store.isSaving)
    }

    // MARK: - Section

    /// The nickname field with a footer that says who sees it.
    private var nicknameSection: some View {
        Section {
            nicknameField
        } footer: {
            Text(footerText)
        }
    }

    /// The message of a failed save, or nothing.
    @ViewBuilder
    private var errorSection: some View {
        if let message = store.errorMessage {
            Section {
                Text(message)
                    .foregroundStyle(.red)
            }
            .transition(.opacity)
        }
    }

    // MARK: - SubView

    /// The nickname field.
    private var nicknameField: some View {
        TextField(nicknamePlaceholder, text: $store.nickname.sending(\.view.nicknameChanged))
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .submitLabel(.done)
            .onSubmit { send(.saveTapped) }
            .disabled(store.isSaving)
    }

    /// Closes the sheet without saving.
    private var cancelButton: some View {
        Button(cancelText) {
            send(.cancelTapped)
        }
        .disabled(store.isSaving)
    }

    /// Saves the nickname, or a spinner while it is being saved.
    @ViewBuilder
    private var saveButton: some View {
        if store.isSaving {
            ProgressView()
        } else {
            Button(saveText) {
                send(.saveTapped)
            }
            .disabled(!store.isSaveEnabled)
        }
    }

    // MARK: - Text

    /// Title of the sheet.
    private var titleText: String {
        String(localized: "How should others see you?")
    }

    /// Says who sees the nickname and that the names stay on the phone.
    private var footerText: String {
        String(localized: "People in your groups and the coach in the gym see your nickname. Your name and surname stay on this device.")
    }

    /// Placeholder of the nickname field.
    private var nicknamePlaceholder: String {
        String(localized: "Nickname")
    }

    /// Label of the cancel button.
    private var cancelText: String {
        String(localized: "Cancel")
    }

    /// Label of the save button.
    private var saveText: String {
        String(localized: "Save")
    }
}

// MARK: - Preview

#Preview {
    NicknamePromptView(
        store: Store(initialState: NicknamePromptFeature.State()) {
            NicknamePromptFeature()
        }
    )
}
