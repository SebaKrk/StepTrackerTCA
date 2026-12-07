//
//  PhasePanelFeature+Destination.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import ComposableArchitecture

extension PhasePanelFeature {

    @Reducer
    enum Destination {

        /// The block's prescribed percentages converted to kilograms.
        case percentLadder(PercentLadderFeature)
    }
}

extension PhasePanelFeature.Destination.State: Equatable {}
