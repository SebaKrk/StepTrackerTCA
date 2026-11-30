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
                #if DEBUG
                diagnosticsSection
                #endif
            }
            .navigationTitle(navigationTitle)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Private views (structure)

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
