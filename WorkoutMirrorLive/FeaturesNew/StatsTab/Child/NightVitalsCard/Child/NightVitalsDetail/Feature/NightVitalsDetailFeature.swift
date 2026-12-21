//
//  NightVitalsDetailFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import ComposableArchitecture

/// The screen behind the night vitals card: each vital sign against its typical range over recent nights.
@Reducer
struct NightVitalsDetailFeature {

    // MARK: - Reducer

    var body: some Reducer<State, Action> {
        BindingReducer()
    }

}
