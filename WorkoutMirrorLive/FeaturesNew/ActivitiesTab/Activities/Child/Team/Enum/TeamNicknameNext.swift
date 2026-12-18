//
//  TeamNicknameNext.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import Foundation

/// What the Team tab opens once the nickname it asked for is saved.
enum TeamNicknameNext: Equatable {

    /// The sheet for naming a new group.
    case createGroup

    /// The camera for scanning an invite.
    case scanInvite
}
