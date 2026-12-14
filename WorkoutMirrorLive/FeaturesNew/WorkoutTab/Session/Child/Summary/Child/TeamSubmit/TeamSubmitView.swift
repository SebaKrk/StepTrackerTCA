//
//  TeamSubmitView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 25/10/2026.
//

import ComposableArchitecture
import SharedModels
import SwiftUI

@ViewAction(for: TeamSubmitFeature.self)
struct TeamSubmitView: View {

    // MARK: - Properties

    @Bindable var store: StoreOf<TeamSubmitFeature>
    @Environment(\.summaryPalette) private var palette

    // MARK: - Body (structure)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            sendToggle
            content
        }
        // App-wide AccentColor is empty — switched-on toggles turn white without an explicit tint.
        .tint(palette.mint)
        .animation(.default, value: store.shareHealthData)
        .onAppear {
            send(.viewDidAppear)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch store.loadState {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, alignment: .leading)
        case .failed:
            Text(unavailableText)
                .font(.footnote)
                .foregroundStyle(.secondary)
        case .success:
            if store.isEnabled {
                divisionPicker
                healthDataToggle
                if store.shareHealthData {
                    windowCaption
                }
            }
        }
    }

    // MARK: - Implementation

    private var sendToggle: some View {
        Toggle(isOn: $store.isEnabled.sending(\.view.enabledChanged)) {
            Label(sendTitle, systemImage: "person.3.fill")
                .font(.headline)
        }
        .disabled(store.loadState != .success)
    }

    private var divisionPicker: some View {
        Picker(divisionTitle, selection: $store.division.sending(\.view.divisionChanged)) {
            Text(rxTitle).tag(BoardDivision.rx)
            Text(scaledTitle).tag(BoardDivision.scaled)
        }
        .pickerStyle(.segmented)
    }

    private var healthDataToggle: some View {
        Toggle(isOn: Binding(
            get: { store.shareHealthData },
            set: { send(.shareHealthDataChanged($0)) }
        )) {
            VStack(alignment: .leading, spacing: 2) {
                Text(healthDataTitle)
                Text(healthDataHint)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var windowCaption: some View {
        if let plan = store.context?.plan {
            Text(String(localized: "Effort counts the first \(plan.sessionMinutes) minutes from the workout start."))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var sendTitle: String {
        guard let name = store.context?.groupName else { return String(localized: "Send to Group") }
        return String(localized: "Send to \(name)")
    }

    // MARK: - Text

    private let divisionTitle = String(localized: "Division")
    private let rxTitle = String(localized: "Rx")
    private let scaledTitle = String(localized: "Scaled")
    private let healthDataTitle = String(localized: "Share kcal and effort points")
    private let healthDataHint = String(localized: "Health data from your heart rate and energy in Health. Members of this group see it next to your result, and effort points place you in the effort ranking. Without it, only your result is sent. You can change this with every workout.")
    private let unavailableText = String(localized: "The group plan isn't available — the result stays only on this phone.")
}
