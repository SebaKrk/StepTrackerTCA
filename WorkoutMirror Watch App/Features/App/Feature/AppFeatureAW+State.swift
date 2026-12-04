//
//  AppFeatureAW+State.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Sciuba on 25/03/2026.
//

import ComposableArchitecture
import HealthKit

/// Implementation of `AppFeatureAW` state.
extension AppFeatureAW {

    @ObservableState
    struct State: Equatable {

        /// Tab selected on the idle screen while no workout is active.
        var idleTab: IdleTab = .readiness

        /// Readiness screen state. Always present — it is the base screen, not a destination.
        var readiness = ReadinessFeature.State()

        /// Presented when a workout session is active on the paired iPhone.
        ///
        /// Set to a new `HRMirrorFeature.State` when `.workoutStarted` arrives,
        /// cleared to `nil` when `.workoutEnded` arrives or the user taps End on Watch.
        @Presents var hrMirror: HRMirrorFeature.State?

        /// Workout configuration that arrived while the PREVIOUS session was
        /// still saving (`hrMirror.isSaving`). Creating a new `HKWorkoutSession`
        /// before `endSession()` finalizes the old one risks a HealthKit
        /// "already active" rejection, so the start is deferred until
        /// `.savedSummaryLoaded` confirms the old session is fully closed.
        var pendingConfiguration: WorkoutConfigurationStream.Payload?

        /// Steps shown after "Start workout": workout type, then class or alone.
        @Presents var workoutSetup: WorkoutSetupFeature.State?

    }

}
