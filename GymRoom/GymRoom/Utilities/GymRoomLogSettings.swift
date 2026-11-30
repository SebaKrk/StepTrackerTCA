//
//  GymRoomLogSettings.swift
//  GymRoom
//
//  Created by Sebastian Ściuba
//

import Foundation

/// The trainer's choice of whether the iPad records class logs.
nonisolated enum GymRoomLogSettings {

    /// The key the choice is stored under.
    static let recordingKey = "gymRoomLogRecording"

    /// Whether class logs are recorded; on until the trainer switches it off.
    static var isRecordingEnabled: Bool {
        UserDefaults.standard.object(forKey: recordingKey) as? Bool ?? true
    }
}
