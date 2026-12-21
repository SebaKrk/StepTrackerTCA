//
//  PRSuggestion.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 19/12/2026.
//

import Foundation
import SharedModels

/// One "add this to the PR Board" candidate derived from the Summary draft.
struct PRSuggestion: Identifiable, Equatable {

    /// Catalog movement the suggestion targets (a bridged lift or a benchmark).
    let movement: PRMovement

    /// Score the editor opens with: the heaviest set of a lift, or the result of a benchmark.
    let score: PRScoreValue

    /// Current board PR to beat; nil = the movement has no entries yet.
    let previousBest: PRScoreValue?

    /// One suggestion per movement, so a recomputed list keeps its rows.
    var id: String { movement.id }
}
