//
//  AthleteIdentity.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import Foundation

/// Who the Watch is on the class board.
nonisolated struct AthleteIdentity: Equatable, Sendable {

    /// Name shown on the athlete's tile.
    let nick: String

    /// Stable identifier the host keys the tile by.
    let deviceID: UUID
}
