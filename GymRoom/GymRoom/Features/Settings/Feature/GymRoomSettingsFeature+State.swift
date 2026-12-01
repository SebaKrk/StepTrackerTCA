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

        /// The address or room a new class starts with; empty when the box set none.
        @Shared(.appStorage(GymRoomDefaultLocation.nameKey))
        var defaultLocation: String = ""

        /// The latitude of the default location; `nil` when the address was typed by hand.
        @Shared(.appStorage(GymRoomDefaultLocation.latitudeKey))
        var defaultLatitude: Double?

        /// The longitude of the default location; `nil` when the address was typed by hand.
        @Shared(.appStorage(GymRoomDefaultLocation.longitudeKey))
        var defaultLongitude: Double?

        /// The address suggestions under the default location field; empty hides them.
        var locationSuggestions: [AddressSuggestion] = []
    }
}
