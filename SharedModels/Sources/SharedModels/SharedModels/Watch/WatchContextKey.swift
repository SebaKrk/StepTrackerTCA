//
//  WatchContextKey.swift
//  SharedModels
//
//  Created by Sebastian Sciuba on 27/09/2026.
//

import Foundation

/// Keys used in the `WCSession` application context dictionary.
///
/// `updateApplicationContext` replaces the ENTIRE dictionary on every call.
/// Any future producer must merge into the existing context rather than
/// overwrite it, or it will silently drop the other keys.
public enum WatchContextKey {

    /// Holds a JSON-encoded `ReadinessSnapshot`.
    public static let readinessSnapshot = "readinessSnapshot"

    /// Holds `true` when readiness needs Pro; sent instead of a snapshot.
    public static let readinessLocked = "readinessLocked"

    /// Holds a `Bool`: whether the iPhone's user wants workout logs recorded.
    public static let workoutLogRecording = "workoutLogRecording"

    /// Holds a `Bool`: whether the iPhone's user wants every heart-rate reading traced in the logs.
    public static let workoutLogVerbose = "workoutLogVerbose"

    /// Holds a `String`: the athlete's name shown on the class board.
    public static let athleteNick = "athleteNick"

    /// Holds an `Int`: the athlete's maximum heart rate, for a workout started on the Watch.
    public static let athleteMaxHeartRate = "athleteMaxHeartRate"

    /// Holds a `String`: the UUID the iPhone uses on the class board, so both devices are one athlete.
    public static let athleteDeviceID = "athleteDeviceID"
}
