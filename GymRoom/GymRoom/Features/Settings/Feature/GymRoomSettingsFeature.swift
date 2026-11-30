//
//  GymRoomSettingsFeature.swift
//  GymRoom
//
//  Created by Sebastian Ściuba
//

import ComposableArchitecture
import Foundation

/// The Settings section of the sidebar: choices the box makes once for this iPad.
@Reducer
struct GymRoomSettingsFeature {

    var body: some Reducer<State, Action> {
        Reduce<State, Action> { state, action in
            switch action {

            case let .view(.logRecordingToggled(isOn)):
                state.$isLogRecordingEnabled.withLock { $0 = isOn }
                return .none
            }
        }
    }
}
