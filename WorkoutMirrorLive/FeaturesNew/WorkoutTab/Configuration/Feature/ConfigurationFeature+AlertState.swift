//
//  ConfigurationFeature+AlertState.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 23/12/2026.
//

import ComposableArchitecture
import Foundation

/// Implementation of `ConfigurationFeature` alerts
extension ConfigurationFeature {

    /// Buttons of the heart-rate broadcasting reminder.
    enum BroadcastAlertAction: Equatable {

        /// The user read the reminder and wants the other sensor.
        case confirmTapped
    }
}

extension AlertState where Action == ConfigurationFeature.BroadcastAlertAction {

    /// Another sensor stays invisible to the iPhone until it broadcasts heart rate.
    static let broadcastReminder = Self {
        TextState(String(localized: "Enable heart rate broadcasting"))
    } actions: {
        ButtonState(action: .confirmTapped) {
            TextState(String(localized: "OK"))
        }
        ButtonState(role: .cancel) {
            TextState(String(localized: "Cancel"))
        }
    } message: {
        TextState(String(localized: "Turn on heart rate broadcasting on your device — on sport watches look for a setting like \"Broadcast Heart Rate\" (Garmin) or \"Share heart rate\" (Polar). Without it the iPhone will not receive any readings."))
    }
}
