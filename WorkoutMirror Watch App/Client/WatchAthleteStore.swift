//
//  WatchAthleteStore.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import Foundation
import SharedModels

/// Keeps what the Watch knows about its athlete, so a workout can start with no iPhone in reach.
nonisolated enum WatchAthleteStore {

    /// Maximum heart rate used until the iPhone sends a real one.
    static let fallbackMaxHeartRate = 190

    /// Storage key for the athlete's name on the class board.
    private static let nickKey = "watchAthleteNick"

    /// Storage key for the athlete's identifier on the class board.
    private static let deviceIDKey = "watchAthleteDeviceID"

    /// Storage key for the last maximum heart rate the Watch learned.
    private static let maxHeartRateKey = "watchAthleteMaxHeartRate"

    /// Stores the athlete keys of an application context; absent keys leave the stored values alone.
    static func apply(context: [String: Any]) {
        let defaults = UserDefaults.standard
        if let nick = context[WatchContextKey.athleteNick] as? String, !nick.isEmpty {
            defaults.set(nick, forKey: nickKey)
        }
        if let deviceID = context[WatchContextKey.athleteDeviceID] as? String, UUID(uuidString: deviceID) != nil {
            defaults.set(deviceID, forKey: deviceIDKey)
        }
        if let maxHeartRate = context[WatchContextKey.athleteMaxHeartRate] as? Int {
            saveMaxHeartRate(maxHeartRate)
        }
    }

    /// Returns the stored identity, generating and storing the missing parts once.
    static func identity() -> AthleteIdentity {
        let defaults = UserDefaults.standard
        let nick: String
        if let storedNick = defaults.string(forKey: nickKey), !storedNick.isEmpty {
            nick = storedNick
        } else {
            nick = "Athlete-\(Int.random(in: 100...999))"
            defaults.set(nick, forKey: nickKey)
        }
        let deviceID: UUID
        if let storedDeviceID = defaults.string(forKey: deviceIDKey).flatMap(UUID.init(uuidString:)) {
            deviceID = storedDeviceID
        } else {
            deviceID = UUID()
            defaults.set(deviceID.uuidString, forKey: deviceIDKey)
        }
        return AthleteIdentity(nick: nick, deviceID: deviceID)
    }

    /// Returns the last known maximum heart rate, or the fallback when none was ever received.
    static func maxHeartRate() -> Int {
        let stored = UserDefaults.standard.integer(forKey: maxHeartRateKey)
        return stored > 0 ? stored : fallbackMaxHeartRate
    }

    /// Stores a maximum heart rate; a zero means "unknown" and is ignored.
    static func saveMaxHeartRate(_ maxHeartRate: Int) {
        guard maxHeartRate > 0 else { return }
        UserDefaults.standard.set(maxHeartRate, forKey: maxHeartRateKey)
    }
}
