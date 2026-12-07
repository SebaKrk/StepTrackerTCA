//
//  WorkoutPlanScoreDetailFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 08/03/2026.
//

import ComposableArchitecture
import SharedModels

/// Displays the stored WOD results of a single `WorkoutPlanScore` execution.
///
/// Opened only when the linked `HKWorkout` is gone from HealthKit — otherwise
/// the history list goes straight to `ActivityDetailsFeature`.
@Reducer
struct WorkoutPlanScoreDetailFeature {

    // MARK: - State

    @ObservableState
    struct State {

        /// The workout plan score being displayed.
        var score: WorkoutPlanScore
    }

    // MARK: - Action

    enum Action {}

    // MARK: - Body

    var body: some Reducer<State, Action> {
        EmptyReducer()
    }
}
