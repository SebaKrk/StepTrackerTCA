//
//  DeveloperSettingsFeature+State.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 14/11/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// Implementation of `DeveloperSettingsFeature` state
extension DeveloperSettingsFeature {

    @ObservableState
    struct State {

        // MARK: - Properties

        /// Whether the next diagnostics bundle carries a copy of the database.
        ///
        /// Off by default — the report alone describes the install without
        /// exposing anyone's training history.
        var includesDatabaseInDiagnostics = false

        /// The user's choice to record workout logs; release builds write nothing without it.
        @Shared(.appStorage(.workoutLogRecording))
        var isRecordingWorkoutLogs = false

        /// The user's choice to trace every heart-rate reading; it counts only while recording is on.
        @Shared(.appStorage(.workoutLogVerbose))
        var isVerboseWorkoutLogs = WorkoutLogStore.isVerboseOnByDefault

        /// Debug builds always record, so there the switch is shown on and cannot be changed.
        var isWorkoutLogRecordingForced: Bool {
            #if DEBUG
            true
            #else
            false
            #endif
        }

        /// Whether the next diagnostics bundle carries workout logs.
        var attachesWorkoutLogs: Bool {
            isRecordingWorkoutLogs || isWorkoutLogRecordingForced
        }

        /// How many workout logs are on this iPhone, read when the screen appears.
        var workoutLogCount = 0

        /// The user's choice to save plan scans; release builds save nothing without it.
        @Shared(.appStorage(.planScanRecording))
        var isRecordingPlanScans = false

        /// Debug builds always save scans, so there the switch is shown on and cannot be changed.
        var isPlanScanRecordingForced: Bool {
            #if DEBUG
            true
            #else
            false
            #endif
        }

        /// Whether plan scans are being saved.
        var recordsPlanScans: Bool {
            isRecordingPlanScans || isPlanScanRecordingForced
        }

        /// How many plan scans are saved, read when the screen appears.
        var planScanCount = 0

        /// Whether the bundle being built holds the plan scans, which decides the row that shows the spinner.
        var isBuildingPlanScans = false

        /// Whether a diagnostics bundle is being built right now.
        var isBuildingDiagnostics = false

        /// Archive waiting in the pre-addressed mail composer, or `nil`.
        var diagnosticsMailURL: URL?

        /// Archive waiting in the share sheet, used when the device has no mail
        /// account — the composer would refuse to open at all.
        var diagnosticsShareURL: URL?

        /// Whether the stored profile has an onboarding date; switched off, onboarding opens on the next launch.
        var isOnboardingCompleted = false
    }
}
