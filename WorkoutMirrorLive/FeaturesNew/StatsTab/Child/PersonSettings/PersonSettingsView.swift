//
//  PersonSettingsView.swift
//  MyFitnessJournal
//
//  Created by Sebastian Sciuba on 21/09/2025.
//

import AppDatabase
import Commons
import ComposableArchitecture
import HealthHub
import SharedModels
import SwiftUI

@ViewAction(for: PersonSettingsFeature.self)
struct PersonSettingsView: View {
    
    // MARK: - Properties
    
    @Bindable var store: StoreOf<PersonSettingsFeature>
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            rootView
                .onAppear {
                    send(.viewDidAppear)
                }
                .toolbar {
                    toolbarButton
                }
                .navigationTitle("Personal Settings")
                .navigationBarTitleDisplayMode(.inline)
                .navigationDestination(
                    item: $store.scope(state: \.destination?.privacySettings, action: \.destination.privacySettings)
                ) { privacyStore in
                    PrivacySettingsView(store: privacyStore)
                }
                .sheet(
                    item: $store.scope(state: \.destination?.editProfile, action: \.destination.editProfile)
                ) { editStore in
                    PersonProfileEditView(store: editStore)
                }
                .navigationDestination(
                    item: $store.scope(state: \.destination?.hrFormulaSettings, action: \.destination.hrFormulaSettings)
                ) { hrStore in
                    HRFormulaSettingsView(store: hrStore)
                }
                .navigationDestination(
                    item: $store.scope(state: \.destination?.heartRateZoneInfo, action: \.destination.heartRateZoneInfo)
                ) { zoneStore in
                    HeartRateZoneInfoView(store: zoneStore)
                }
        }
    }
    
    // MARK: - SubView
    
    private var rootView: some View {
        List {
            Section {
                coreMetricsCell("Name", store.userProfile?.name ?? "-")
                coreMetricsCell("Surname", store.userProfile?.surname ?? "-")
                coreMetricsCell("Nickname", store.userProfile?.nickname ?? "-")
            } header: {
                Text("Identity")
            } footer: {
                Text("Tap to edit your profile.")
            }
            .contentShape(Rectangle())
            .onTapGesture {
                send(.editProfileTapped)
            }
            Section {
                coreMetricsCell("Height", store.height.map { "\($0.value)" })
                coreMetricsCell("Age", store.age.map { "\($0)" })
                coreMetricsCell("Weight", store.weight.map { $0.value.formatted(MetricFormatter.oneDecimal) })
                coreMetricsCell("Sex", store.sex?.displayName)
            } header: {
                Text("Personal Info")
            }
            Section {
                coreMetricsCell("Plan", store.subscriptionTier.name)
            } header: {
                Text("Subscription Plan")
            }
            Section {
                coreMetricsCell(String(localized: "Resting heart rate"), store.restingHeartRate.map { "\(Int($0.value))" } ?? "-")
                coreMetricsCell(String(localized: "Max heart rate"), store.maxHR.map { "\($0)" } ?? "-")
                hrFormulaRow
                heartRateZonesRow
            } header: {
                Text(String(localized: "Heart rate & activity"))
            } footer: {
                Text(String(localized: "Your personal data is used to calculate accurate heart-rate zones, calories burned and training recommendations. It stays on this device unless you send a diagnostics bundle yourself."))
            }

            Section {
                privacyRow
            } footer: {
                Text(String(localized: "AI, diagnostics and your data in the cloud."))
            }
        }
    }

    private var privacyRow: some View {
        HStack {
            Image(systemName: "lock.shield.fill")
                .foregroundStyle(.secondary)
            Text(String(localized: "Privacy & data"))
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            send(.privacyTapped)
        }
    }
    
    @ToolbarContentBuilder
    private var toolbarButton: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                send(.xMarkButtonTapped)
            } label: {
                Image(systemName: "xmark")
            }
        }
    }
    
    private var hrFormulaRow: some View {
        HStack {
            Text(String(localized: "Max HR formula"))
            Spacer()
            Text(store.hrFormula.title)
                .foregroundStyle(.secondary)
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            send(.hrFormulaTapped)
        }
    }

    private var heartRateZonesRow: some View {
        HStack {
            Text(String(localized: "Heart rate zones & points"))
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            send(.heartRateZonesTapped)
        }
    }

    private func coreMetricsCell(_ key: String, _ value: String?) -> some View {
        HStack {
            Text(key)
            Spacer()
            if let value, !value.isEmpty {
                Text(value)
            } else {
                Text("-")
            }
        }
    }

}

// MARK: - Preview

#Preview {
    let _ = prepareDependencies {
        try? $0.bootstrapDatabase()
    }
    PersonSettingsView(
        store: Store(
            initialState: PersonSettingsFeature.State(
                userProfile: UserProfile(
                    id: UUID(),
                    email: "jan@example.com",
                    name: "Jan",
                    surname: "Kowalski",
                    nickname: "janek"
                )
            )
        ) {
            PersonSettingsFeature()
        }
    )
}
