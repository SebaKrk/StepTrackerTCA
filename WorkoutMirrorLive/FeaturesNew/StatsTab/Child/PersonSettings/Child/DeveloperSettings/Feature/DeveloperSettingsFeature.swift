//
//  DeveloperSettingsFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 14/11/2026.
//

import ComposableArchitecture
import Foundation
import IssueReporting
import SharedModels

@Reducer
struct DeveloperSettingsFeature {

    // MARK: - Dependency

    @Dependency(\.diagnosticsClient) var diagnosticsClient

    @Dependency(\.watchConnectivityClient) var watchConnectivityClient

    @Dependency(\.workoutLogClient) var workoutLogClient

    @Dependency(\.userProfileClient) var userProfileClient

    @Dependency(\.date.now) var now

    // MARK: - Reducer

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {

                // MARK: - Action
            case let .diagnosticsBundleReady(url):
                state.isBuildingDiagnostics = false
                state.isBuildingPlanScans = false

                guard let url else { return .none }

                // A device with no mail account opens nothing at all, so the
                // share sheet stands in and the footer carries the address.
                if diagnosticsClient.canSendMail() {
                    state.diagnosticsMailURL = url
                } else {
                    state.diagnosticsShareURL = url
                }

                return .none

            case let .planScanCountLoaded(count):
                state.planScanCount = count
                return .none

            case let .workoutLogCountLoaded(count):
                state.workoutLogCount = count
                return .none

            case let .onboardingStatusLoaded(isCompleted):
                state.isOnboardingCompleted = isCompleted
                return .none

                // MARK: - View Action
            case .view(.includeDatabaseToggled):
                state.includesDatabaseInDiagnostics.toggle()
                return .none

            case .view(.recordWorkoutLogsToggled):
                guard !state.isWorkoutLogRecordingForced, !state.isBuildingDiagnostics else { return .none }
                let isRecording = !state.isRecordingWorkoutLogs
                state.$isRecordingWorkoutLogs.withLock { $0 = isRecording }

                // Switching off deletes every log, so the delete button has nothing left to offer.
                if !isRecording { state.workoutLogCount = 0 }

                return .run { [diagnosticsClient, workoutLogClient, watchConnectivityClient] _ in
                    // Switching off is a promise that nothing stays behind, on either device.
                    if !isRecording {
                        await workoutLogClient.removeAll()
                        diagnosticsClient.discardBundles()
                    }
                    await watchConnectivityClient.publishWorkoutLogRecording(isRecording)
                }

            case .view(.verboseWorkoutLogsToggled):
                guard state.attachesWorkoutLogs else { return .none }
                let isVerbose = !state.isVerboseWorkoutLogs
                state.$isVerboseWorkoutLogs.withLock { $0 = isVerbose }

                // The same publish carries both choices to the Watch.
                return .run { [watchConnectivityClient] _ in
                    await watchConnectivityClient.publishWorkoutLogRecording(WorkoutLogStore.isRecordingEnabled)
                }

            case .view(.deleteWorkoutLogsTapped):
                guard !state.isBuildingDiagnostics, state.workoutLogCount > 0 else { return .none }
                state.workoutLogCount = 0

                // The same sweep as switching recording off, so no archive keeps a copy of what was just deleted.
                return .run { [diagnosticsClient, workoutLogClient] send in
                    await workoutLogClient.removeAll()
                    diagnosticsClient.discardBundles()
                    // Recording stays on, so a line written right after the sweep brings a file back.
                    await send(.workoutLogCountLoaded(workoutLogClient.logFiles().count))
                }

            case .view(.sendDiagnosticsTapped):
                guard !state.isBuildingDiagnostics else { return .none }
                state.isBuildingDiagnostics = true

                let includesDatabase = state.includesDatabaseInDiagnostics

                return .run { [diagnosticsClient] send in
                    let url = try await diagnosticsClient.makeBundle(includesDatabase)
                    await send(.diagnosticsBundleReady(url))
                } catch: { error, send in
                    reportIssue(error)
                    await send(.diagnosticsBundleReady(nil))
                }

            case .view(.task):
                // Off the main actor: the first read creates the scans folder.
                return .run { [diagnosticsClient, workoutLogClient, userProfileClient] send in
                    await send(.planScanCountLoaded(diagnosticsClient.scanRunCount()))
                    await send(.workoutLogCountLoaded(workoutLogClient.logFiles().count))
                    let profile = try? await userProfileClient.fetch()
                    await send(.onboardingStatusLoaded(profile?.onboardedAt != nil))
                }

            case .view(.recordPlanScansToggled):
                guard !state.isPlanScanRecordingForced, !state.isBuildingDiagnostics else { return .none }
                let isRecording = !state.isRecordingPlanScans
                state.$isRecordingPlanScans.withLock { $0 = isRecording }

                // Switching off is a promise that no board photo stays behind.
                guard !isRecording else { return .none }
                state.planScanCount = 0

                return .run { [diagnosticsClient] _ in
                    diagnosticsClient.removeScanRuns()
                    diagnosticsClient.discardBundles()
                }

            case .view(.sendPlanScansTapped):
                guard !state.isBuildingDiagnostics, state.planScanCount > 0 else { return .none }
                state.isBuildingDiagnostics = true
                state.isBuildingPlanScans = true

                // The archive goes through the same composer and share sheet as the diagnostics.
                return .run { [diagnosticsClient] send in
                    let url = try await diagnosticsClient.makeScansBundle()
                    await send(.diagnosticsBundleReady(url))
                } catch: { error, send in
                    reportIssue(error)
                    await send(.diagnosticsBundleReady(nil))
                }

            case .view(.diagnosticsDeliveryDismissed):
                let wasMailed = state.diagnosticsMailURL != nil
                state.diagnosticsMailURL = nil
                state.diagnosticsShareURL = nil

                // The composer already holds the archive in memory; a share target may still be reading the file.
                guard wasMailed else { return .none }

                return .run { [diagnosticsClient] _ in
                    diagnosticsClient.discardBundles()
                }

            case .view(.onboardingCompletedToggled):
                let isCompleted = !state.isOnboardingCompleted
                state.isOnboardingCompleted = isCompleted

                // The tab bar reads the date only at launch, so the change shows on the next start.
                return .run { [userProfileClient, now] send in
                    guard var profile = try await userProfileClient.fetch() else {
                        await send(.onboardingStatusLoaded(false))
                        return
                    }
                    profile.onboardedAt = isCompleted ? now : nil
                    try await userProfileClient.save(profile)
                } catch: { error, send in
                    reportIssue(error)
                    await send(.onboardingStatusLoaded(!isCompleted))
                }

            }
        }
    }
}
