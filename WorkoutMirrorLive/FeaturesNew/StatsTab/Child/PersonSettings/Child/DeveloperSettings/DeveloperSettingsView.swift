//
//  DeveloperSettingsView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 14/11/2026.
//

import ComposableArchitecture
import SharedModels
import SwiftUI

@ViewAction(for: DeveloperSettingsFeature.self)
struct DeveloperSettingsView: View {

    // MARK: - Properties

    @Bindable var store: StoreOf<DeveloperSettingsFeature>

    // MARK: - Body

    var body: some View {
        rootView
            .navigationTitle(Text(String(localized: "Diagnostics")))
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: isSendingMail) {
                diagnosticsMailComposer
            }
            .sheet(isPresented: isSharingDiagnostics) {
                diagnosticsShareSheet
            }
            .task { send(.task) }
    }

    // MARK: - SubView

    private var rootView: some View {
        List {
            workoutLogsSection
            verboseWorkoutLogsSection
            deleteWorkoutLogsSection
            diagnosticsSection
            sendDiagnosticsSection
            planScansSection
            sendPlanScansSection
            #if DEBUG
            testingSection
            #endif
        }
    }

    private var workoutLogsSection: some View {
        Section {
            recordWorkoutLogsToggle
        } header: {
            Text(String(localized: "Workout logs"))
        } footer: {
            Text(workoutLogsFooterText)
        }
    }

    /// A footer belongs to a section, so the verbose switch gets one to keep its text right under it.
    private var verboseWorkoutLogsSection: some View {
        Section {
            verboseWorkoutLogsToggle
        } footer: {
            Text(verboseWorkoutLogsFooterText)
        }
    }

    /// An action apart from the switches, with its text right under it, like the send rows.
    private var deleteWorkoutLogsSection: some View {
        Section {
            deleteWorkoutLogsRow
        } footer: {
            Text(deleteWorkoutLogsFooterText)
        }
    }

    private var diagnosticsSection: some View {
        Section {
            attachDatabaseToggle
        } header: {
            Text(String(localized: "Diagnostics"))
        } footer: {
            Text(diagnosticsFooterText)
                .animation(.default, value: store.includesDatabaseInDiagnostics)
                .animation(.default, value: store.attachesWorkoutLogs)
        }
    }

    /// Its own section, the way Settings separates an action from the switches
    /// that configure it.
    private var sendDiagnosticsSection: some View {
        Section {
            sendDiagnosticsRow
        } footer: {
            Text(String(localized: "Sent to \(DiagnosticsRecipient.address)."))
        }
    }

    /// Board photos get a section of their own, so they can be saved and sent apart from the logs.
    private var planScansSection: some View {
        Section {
            recordPlanScansToggle
        } header: {
            Text(String(localized: "Plan scans"))
        } footer: {
            Text(planScansFooterText)
        }
    }

    /// Its own section for the same reason as the diagnostics: an action apart from its switch.
    private var sendPlanScansSection: some View {
        Section {
            sendPlanScansRow
        } footer: {
            Text(sendPlanScansFooterText)
                .animation(.default, value: store.planScanCount)
        }
    }

    private var recordWorkoutLogsToggle: some View {
        Toggle(isOn: recordsWorkoutLogs) {
            Text(String(localized: "Record workout logs"))
        }
        .tint(.green)
        // Switching off sweeps the temporary folder, which would pull a bundle being built from under it.
        .disabled(store.isWorkoutLogRecordingForced || store.isBuildingDiagnostics)
    }

    /// Switch for tracing every reading; it works only while recording is on.
    private var verboseWorkoutLogsToggle: some View {
        Toggle(isOn: verboseWorkoutLogs) {
            Text(String(localized: "Verbose logs"))
        }
        .tint(.green)
        .disabled(!store.attachesWorkoutLogs || store.isBuildingDiagnostics)
    }

    /// Deletes without asking, as switching recording off does; off while no log exists.
    private var deleteWorkoutLogsRow: some View {
        Button(role: .destructive) {
            send(.deleteWorkoutLogsTapped)
        } label: {
            HStack {
                Spacer()
                Text(String(localized: "Delete workout logs"))
                Spacer()
            }
        }
        // Deleting sweeps the temporary folder, which would pull a bundle being built from under it.
        .disabled(store.isBuildingDiagnostics || store.workoutLogCount == 0)
    }

    private var attachDatabaseToggle: some View {
        Toggle(isOn: attachesDatabase) {
            Text(String(localized: "Attach database"))
        }
        .tint(.green)
    }

    /// An action, not a destination — so no chevron, and a real `Button` rather
    /// than a tap gesture, which VoiceOver would never announce as tappable.
    private var sendDiagnosticsRow: some View {
        Button {
            send(.sendDiagnosticsTapped)
        } label: {
            HStack {
                Spacer()
                Text(String(localized: "Send diagnostics"))
                Spacer()
            }
            .overlay(alignment: .trailing) {
                if store.isBuildingDiagnostics && !store.isBuildingPlanScans {
                    ProgressView()
                }
            }
            .animation(.default, value: store.isBuildingDiagnostics)
        }
        .disabled(store.isBuildingDiagnostics)
    }

    /// Switch for saving the board photos; the debug build keeps it on.
    private var recordPlanScansToggle: some View {
        Toggle(isOn: recordsPlanScans) {
            Text(String(localized: "Save plan scans"))
        }
        .tint(.green)
        // Switching off deletes the scans and sweeps the temporary folder, which would pull a bundle being built from under it.
        .disabled(store.isPlanScanRecordingForced || store.isBuildingDiagnostics)
    }

    /// Nothing to send until a scan is saved, so the button stays off while the count is zero.
    private var sendPlanScansRow: some View {
        Button {
            send(.sendPlanScansTapped)
        } label: {
            HStack {
                Spacer()
                Text(String(localized: "Send plan scans"))
                Spacer()
            }
            .overlay(alignment: .trailing) {
                if store.isBuildingPlanScans {
                    ProgressView()
                }
            }
            .animation(.default, value: store.isBuildingPlanScans)
        }
        .disabled(store.isBuildingDiagnostics || store.planScanCount == 0)
    }

    /// Debug-only tools for testing first-launch flows on a real device.
    private var testingSection: some View {
        Section {
            onboardingCompletedToggle
        } header: {
            Text(String(localized: "Testing"))
        } footer: {
            Text(String(localized: "The change takes effect the next time the app starts."))
        }
    }

    /// Switch that clears or restores the onboarding date in the profile.
    private var onboardingCompletedToggle: some View {
        Toggle(isOn: completesOnboarding) {
            Text(String(localized: "Onboarding completed"))
        }
        .tint(.green)
    }

    // MARK: - Sheets

    @ViewBuilder
    private var diagnosticsMailComposer: some View {
        if let url = store.diagnosticsMailURL {
            DiagnosticsMailComposer(url: url) {
                send(.diagnosticsDeliveryDismissed)
            }
        }
    }

    @ViewBuilder
    private var diagnosticsShareSheet: some View {
        if let url = store.diagnosticsShareURL {
            DiagnosticsShareSheet(url: url) {
                send(.diagnosticsDeliveryDismissed)
            }
        }
    }

    // MARK: - Bindings

    private var recordsWorkoutLogs: Binding<Bool> {
        Binding(
            get: { store.attachesWorkoutLogs },
            set: { _ in send(.recordWorkoutLogsToggled) }
        )
    }

    /// On only while recording is on too, because nothing is traced otherwise.
    private var verboseWorkoutLogs: Binding<Bool> {
        Binding(
            get: { store.attachesWorkoutLogs && store.isVerboseWorkoutLogs },
            set: { _ in send(.verboseWorkoutLogsToggled) }
        )
    }

    private var attachesDatabase: Binding<Bool> {
        Binding(
            get: { store.includesDatabaseInDiagnostics },
            set: { _ in send(.includeDatabaseToggled) }
        )
    }

    /// On while scans are saved, which in the debug build is always.
    private var recordsPlanScans: Binding<Bool> {
        Binding(
            get: { store.recordsPlanScans },
            set: { _ in send(.recordPlanScansToggled) }
        )
    }

    /// On while the profile has an onboarding date.
    private var completesOnboarding: Binding<Bool> {
        Binding(
            get: { store.isOnboardingCompleted },
            set: { _ in send(.onboardingCompletedToggled) }
        )
    }

    /// Presented only once an archive exists, so the composer never opens empty.
    private var isSendingMail: Binding<Bool> {
        Binding(
            get: { store.diagnosticsMailURL != nil },
            set: { isPresented in
                guard !isPresented else { return }
                send(.diagnosticsDeliveryDismissed)
            }
        )
    }

    private var isSharingDiagnostics: Binding<Bool> {
        Binding(
            get: { store.diagnosticsShareURL != nil },
            set: { isPresented in
                guard !isPresented else { return }
                send(.diagnosticsDeliveryDismissed)
            }
        )
    }

    // MARK: - Text

    /// Says that verbose logs trace every reading, which makes the file much larger.
    private var verboseWorkoutLogsFooterText: String {
        String(localized: "Verbose logs add a line for every heart rate reading on its way from the Watch to the iPhone and the iPad, and make the logs much larger. Use them for a test.")
    }

    /// Says what the button deletes and that recording stays on.
    private var deleteWorkoutLogsFooterText: String {
        String(localized: "Deletes the workout logs on this iPhone, those received from the Watch included. Recording stays on.")
    }

    /// Says what is recorded, for how long, and that switching off deletes it.
    private var workoutLogsFooterText: String {
        String(localized: "Records workout and connection events on this iPhone and on Apple Watch, with heart rate every 30 seconds. Logs are kept for 7 days and leave the device only with diagnostics. Turning this off deletes them.")
    }

    /// Says what is kept, how many scans, and that they leave the device only when sent.
    private var planScansFooterText: String {
        String(localized: "Keeps the photo of each scanned board and what was read from it, for the last \(ScanRunStore.runLimit) scans. They leave the device only when you send them. Turning this off deletes them.")
    }

    /// Says where the scans go, or that there is nothing to send yet.
    private var sendPlanScansFooterText: String {
        if store.planScanCount == 0 {
            return String(localized: "No plan scans are saved yet.")
        }
        return String(localized: "Sent to \(DiagnosticsRecipient.address).")
    }

    /// Says plainly what the next bundle will carry, because the two answers
    /// differ by a whole training history.
    private var diagnosticsFooterText: String {
        if store.includesDatabaseInDiagnostics {
            return String(localized: "The bundle will carry your full training history and your profile.")
        }
        if store.attachesWorkoutLogs {
            return String(localized: "The bundle describes the app — versions, migrations and row counts — and carries your workout logs, heart rate included.")
        }
        return String(localized: "The bundle describes the app only — versions, migrations and row counts. No training data leaves the device.")
    }
}

// MARK: - Preview

#Preview {
    NavigationStack {
        DeveloperSettingsView(
            store: Store(initialState: DeveloperSettingsFeature.State()) {
                DeveloperSettingsFeature()
            }
        )
    }
}
