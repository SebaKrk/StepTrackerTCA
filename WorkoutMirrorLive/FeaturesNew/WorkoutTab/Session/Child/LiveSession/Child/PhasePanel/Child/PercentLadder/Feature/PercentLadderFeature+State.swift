//
//  PercentLadderFeature+State.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import ComposableArchitecture
import SharedModels

/// Implementation of `PercentLadderFeature` state.
extension PercentLadderFeature {

    @ObservableState
    struct State: Equatable {

        /// One ladder per movement of the block that prescribes percentages.
        let ladders: [PercentLadder]

        /// Whether the plan card already shows these kilograms.
        let isApplied: Bool

        /// `true` when at least one movement has a record to convert from.
        var canApply: Bool {
            ladders.contains { $0.recordKilograms != nil }
        }

    }

}
