//
//  WorkoutSetupFeature+Action.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import SharedModels

/// Implementation of `WorkoutSetupFeature` action.
extension WorkoutSetupFeature {

    @CasePathable
    enum Action: ViewAction {

        // MARK: - Delegate

        /// Delegate actions sent to the parent (`AppFeatureAW`).
        case delegate(Delegate)

        @CasePathable
        enum Delegate {

            /// The setup is complete and the workout can start.
            case finished(workoutType: WorkoutType)
        }

        // MARK: - View Actions

        /// Everything the user does on the setup screens.
        case view(ViewAction)

        @CasePathable
        enum ViewAction {

            /// Called when the user picks a workout type.
            case workoutTypeTapped(WorkoutType)

            /// Called when the user leaves the setup without starting.
            case cancelTapped
        }
    }
}
