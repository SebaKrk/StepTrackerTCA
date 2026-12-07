//
//  PercentLadderFeature+State.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// Implementation of `PercentLadderFeature` state.
extension PercentLadderFeature {

    @ObservableState
    struct State: Equatable {

        /// One ladder per movement of the block that prescribes percentages.
        var ladders: [PercentLadder]

        /// The ladders the plan card shows now, by exercise id.
        let applied: [UUID: PercentLadder]

        /// `true` when applying would change what the plan card shows.
        var canApply: Bool {
            ladders.contains { $0.baseKilograms != nil && applied[$0.id] != $0 }
        }

        /// `true` when the plan card shows kilograms for any movement of this block.
        var hasApplied: Bool {
            ladders.contains { applied[$0.id] != nil }
        }

    }

}
