//
//  PercentLadderFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import ComposableArchitecture
import SharedModels

/// Sheet converting the current block's prescribed percentages to kilograms.
@Reducer
struct PercentLadderFeature {

    // MARK: - Dependency

    @Dependency(\.dismiss) var dismiss

    // MARK: - Reducer

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {

            case .view(.closeTapped):
                return .run { _ in await dismiss() }

            case .view(.applyTapped):
                guard state.canApply else { return .none }
                return .send(.delegate(.applied(state.ladders)))

            case .view(.revertTapped):
                return .send(.delegate(.reverted(state.ladders.map(\.id))))

            case .delegate:
                return .none

            }
        }
    }

}
