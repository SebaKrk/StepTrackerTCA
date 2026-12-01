//
//  GymRoomSettingsView.swift
//  GymRoom
//
//  Created by Sebastian Ściuba
//

import ComposableArchitecture
import SwiftUI

/// The Settings section: one form with the choices the box makes for this iPad.
@ViewAction(for: GymRoomSettingsFeature.self)
struct GymRoomSettingsView: View {

    // MARK: - Properties

    /// The store of the Settings section.
    @Bindable var store: StoreOf<GymRoomSettingsFeature>

    // MARK: - Body

    var body: some View {
        NavigationStack {
            Form {
                defaultLocationSection
                #if DEBUG
                diagnosticsSection
                #endif
            }
            .animation(.default, value: store.locationSuggestions)
            .navigationTitle(navigationTitle)
            .onDisappear { send(.viewDidDisappear) }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Private views (structure)

    /// The section with the location a new class starts with.
    private var defaultLocationSection: some View {
        Section {
            defaultLocationField
            ForEach(store.locationSuggestions) { suggestion in
                addressSuggestionRow(suggestion)
            }
        } header: {
            Text(defaultLocationHeader)
        } footer: {
            Text(defaultLocationFooter)
        }
    }

    /// The field for the default address or room, with live address suggestions.
    private var defaultLocationField: some View {
        TextField(
            defaultLocationPlaceholder,
            text: Binding(
                get: { store.defaultLocation },
                set: { send(.defaultLocationChanged($0)) }
            )
        )
        .textInputAutocapitalization(.words)
        .submitLabel(.done)
    }

    /// One tappable address suggestion: the place name over its address.
    private func addressSuggestionRow(_ suggestion: AddressSuggestion) -> some View {
        Button {
            send(.addressSuggestionTapped(suggestion))
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(suggestion.title)
                    .font(.body)
                    .foregroundStyle(.primary)
                if !suggestion.subtitle.isEmpty {
                    Text(suggestion.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    /// The section with the log switch; debug builds only, as a release build records nothing.
    private var diagnosticsSection: some View {
        Section {
            logRecordingToggle
        } header: {
            Text(diagnosticsHeader)
        } footer: {
            Text(diagnosticsFooter)
        }
    }

    /// The switch that turns class logs on and off.
    private var logRecordingToggle: some View {
        Toggle(
            isOn: Binding(
                get: { store.isLogRecordingEnabled },
                set: { send(.logRecordingToggled($0)) }
            )
        ) {
            Text(logRecordingLabel)
        }
    }

    // MARK: - Private content (implementation)

    /// The title of the screen.
    private var navigationTitle: String {
        String(localized: "Settings", bundle: .main)
    }

    /// The header of the default location section.
    private var defaultLocationHeader: String {
        String(localized: "Default location", bundle: .main)
    }

    /// The text under the default location field.
    private var defaultLocationFooter: String {
        String(localized: "New classes start with this location. You can still change it for a single class.", bundle: .main)
    }

    /// The placeholder of the default location field, the same as in class creation.
    private var defaultLocationPlaceholder: String {
        String(localized: "Address or room (e.g. Iron Den)", bundle: .main)
    }

    /// The header of the diagnostics section.
    private var diagnosticsHeader: String {
        String(localized: "Diagnostics", bundle: .main)
    }

    /// The text under the log switch.
    private var diagnosticsFooter: String {
        String(localized: "Class logs are saved on this iPad. When off, nothing is recorded.", bundle: .main)
    }

    /// The label of the log switch.
    private var logRecordingLabel: String {
        String(localized: "Collect logs", bundle: .main)
    }
}

#Preview {
    GymRoomSettingsView(
        store: Store(initialState: GymRoomSettingsFeature.State()) {
            GymRoomSettingsFeature()
        }
    )
}
