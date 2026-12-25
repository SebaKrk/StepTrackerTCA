//
//  HeartRateSourceStatus.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 22/12/2026.
//

/// What the setup screen knows about the picked heart-rate source before the start.
enum HeartRateSourceStatus: Equatable {

    /// The heart-rate belt is linked to this iPhone.
    case connected

    /// The heart-rate belt is not linked to this iPhone.
    case disconnected

    /// An Apple Watch is paired; whether it is in reach is not known.
    case paired

    /// No Apple Watch can take the workout.
    case notPaired

    /// Whether the workout would start differently than the user picked.
    var isWarning: Bool {
        switch self {
        case .disconnected, .notPaired:
            true
        case .connected, .paired:
            false
        }
    }

    /// Whether the state gets a mark; pairing alone does not prove the watch is in reach.
    var hasBadge: Bool {
        switch self {
        case .connected, .disconnected, .notPaired:
            true
        case .paired:
            false
        }
    }
}
