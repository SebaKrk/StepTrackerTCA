//
//  HealthMetricSummaryCardFeature+OnboardingSample.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import ComposableArchitecture
import SharedModels

extension HealthMetricSummaryCardFeature.State {

    /// Four ready tiles with the sample signals; the tier is a private copy, so no saved setting changes.
    static var onboardingSample: Self {
        var state = Self()
        state.$subscriptionTier = Shared(value: .pro)
        state.components = TrainingReadinessResult.sample.components
        state.contentState = .ready(.pro)
        return state
    }
}
