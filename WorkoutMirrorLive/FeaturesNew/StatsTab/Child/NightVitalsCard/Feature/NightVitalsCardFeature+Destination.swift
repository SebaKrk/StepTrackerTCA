//
//  NightVitalsCardFeature+Destination.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import ComposableArchitecture

/// Implementation of `NightVitalsCardFeature` destination
extension NightVitalsCardFeature {

    @Reducer
    enum Destination {

        /// Each vital sign against its typical range over recent nights.
        case details(NightVitalsDetailFeature)
    }

}
