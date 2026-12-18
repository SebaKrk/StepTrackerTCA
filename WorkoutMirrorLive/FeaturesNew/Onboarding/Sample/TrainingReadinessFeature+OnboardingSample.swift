//
//  TrainingReadinessFeature+OnboardingSample.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import ComposableArchitecture
import SharedModels
import SwiftUI

extension TrainingReadinessFeature.State {

    /// A ready card with the sample score; tier and colour are private copies, so no saved setting changes.
    static var onboardingSample: Self {
        var state = Self()
        state.$subscriptionTier = Shared(value: .pro)
        state.$color = Shared(value: TrainingReadinessResult.sample.readinessLevel.color)
        state.readinessResult = .sample
        state.contentState = .ready(.pro)
        return state
    }
}
