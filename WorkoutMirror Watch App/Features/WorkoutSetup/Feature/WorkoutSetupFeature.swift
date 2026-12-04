//
//  WorkoutSetupFeature.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import SharedModels

/// Lets the user pick a workout type after "Start workout"; a class is joined later, from the running workout.
@Reducer
struct WorkoutSetupFeature {

    // MARK: - Dependencies

    /// Closes the setup when the user leaves it.
    @Dependency(\.dismiss) var dismiss

    // MARK: - Reducer

    var body: some Reducer<State, Action> {
        Reduce { _, action in
            switch action {

            // MARK: - View Actions

            case let .view(.workoutTypeTapped(workoutType)):
                return .send(.delegate(.finished(workoutType: workoutType)))

            case .view(.cancelTapped):
                return .run { [dismiss] _ in
                    await dismiss()
                }

            // MARK: - Delegate

            case .delegate:
                return .none
            }
        }
    }
}
