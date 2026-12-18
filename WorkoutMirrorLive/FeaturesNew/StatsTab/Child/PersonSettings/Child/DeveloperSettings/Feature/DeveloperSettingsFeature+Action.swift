//
//  DeveloperSettingsFeature+Action.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 14/11/2026.
//

import ComposableArchitecture
import Foundation

/// Implementation of `DeveloperSettingsFeature` action
extension DeveloperSettingsFeature {

    @CasePathable
    enum Action: ViewAction {

        // MARK: - Actions

        /// Called when the diagnostics bundle finished building — `nil` on failure
        case diagnosticsBundleReady(URL?)

        /// Called when the saved plan scans were counted
        case planScanCountLoaded(Int)

        /// Called when the workout logs on this iPhone were counted
        case workoutLogCountLoaded(Int)

        /// Called when the profile was read or written by the onboarding switch — `true` when it has an onboarding date
        case onboardingStatusLoaded(Bool)

        // MARK: - View Actions

        case view(View)

        enum View {

            /// Action triggered when the "attach database" switch is flipped.
            case includeDatabaseToggled

            /// Action triggered when the "record workout logs" switch is flipped.
            case recordWorkoutLogsToggled

            /// Action triggered when the "verbose logs" switch is flipped.
            case verboseWorkoutLogsToggled

            /// Action triggered when the "delete workout logs" row is tapped — removes every workout log.
            case deleteWorkoutLogsTapped

            /// Action triggered when the diagnostics row is tapped — builds the bundle.
            case sendDiagnosticsTapped

            /// Action triggered when the composer or share sheet closes, sent or not.
            case diagnosticsDeliveryDismissed

            /// Action triggered when the screen appears — reads how many plan scans and workout logs are saved.
            case task

            /// Action triggered when the "save plan scans" switch is flipped.
            case recordPlanScansToggled

            /// Action triggered when the plan scans row is tapped — builds the scans bundle.
            case sendPlanScansTapped

            /// Action triggered when the Debug-only "onboarding completed" switch is flipped.
            case onboardingCompletedToggled
        }
    }
}
