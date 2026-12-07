//
//  WorkoutPlanScoreListCancelID.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import Foundation

/// Cancel identifiers used by `WorkoutPlanScoreListFeature` effects.
nonisolated enum WorkoutPlanScoreListCancelID: Hashable, Sendable {

    /// Effort-points fetch; restarted on every reload so a late result cannot overwrite a newer one.
    case effortPoints
}
