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

    /// Identifies the wait before the "move closer" hint.
    case searchHint

    /// Identifies the short wait before the joined haptic, in which a refused code can still arrive.
    case joinConfirmation
}
