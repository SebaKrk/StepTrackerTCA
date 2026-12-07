//
//  PercentLadderFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import ComposableArchitecture
import Foundation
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

            case let .view(.baseChanged(exerciseId, kilograms)):
                guard let index = state.ladders.firstIndex(where: { $0.id == exerciseId }) else { return .none }
                let ladder = state.ladders[index]
                // The first step of a movement without a record lands on the empty bar, whichever way it goes.
                var base = ladder.baseKilograms == nil ? PercentLadderBuilder.emptyBarKilograms : kilograms
                // Stepping away and back must give the record itself, not a float beside it.
                if let record = ladder.recordKilograms, abs(record - base) < 0.01 {
                    base = record
                }
                state.ladders[index] = PercentLadderBuilder.rebased(ladder, to: base)
                return .none

            case let .view(.backToRecordTapped(exerciseId)):
                guard
                    let index = state.ladders.firstIndex(where: { $0.id == exerciseId }),
                    let record = state.ladders[index].recordKilograms
                else { return .none }
                state.ladders[index] = PercentLadderBuilder.rebased(state.ladders[index], to: record)
                return .none

            case .view(.revertTapped):
                return .send(.delegate(.reverted(state.ladders.map(\.id))))

            case .delegate:
                return .none

            }
        }
    }

}
