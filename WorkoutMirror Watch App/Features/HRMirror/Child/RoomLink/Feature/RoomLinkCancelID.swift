//
//  RoomLinkCancelID.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

/// Cancel identifiers of `RoomLinkFeature` long-running effects.
nonisolated enum RoomLinkCancelID: Hashable, Sendable {

    /// Identifies the subscription to the Bluetooth link's events.
    case peerEvents

    /// Identifies the reconnect window timer.
    case searchTimeout
}
