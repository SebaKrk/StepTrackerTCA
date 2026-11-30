//
//  GymRoomSettingsFeature+State.swift
//  GymRoom
//
//  Created by Sebastian Ściuba
//

import ComposableArchitecture
import Foundation

extension GymRoomSettingsFeature {

    @ObservableState
    struct State {

        /// Whether class logs are recorded on this iPad; the logger reads the same stored value.
        @Shared(.appStorage(GymRoomLogSettings.recordingKey))
        var isLogRecordingEnabled: Bool = true
    }
}
