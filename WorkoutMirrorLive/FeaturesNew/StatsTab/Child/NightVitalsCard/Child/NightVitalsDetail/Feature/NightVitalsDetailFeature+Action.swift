//
//  NightVitalsDetailFeature+Action.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import ComposableArchitecture

/// Implementation of `NightVitalsDetailFeature` action
extension NightVitalsDetailFeature {

    @CasePathable
    enum Action: BindableAction {

        /// Changes made through bindings, such as the night picked on a chart.
        case binding(BindingAction<State>)
    }

}
