//
//  NightVitalStatus.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import Foundation

/// Where last night's value sits against the user's own typical range.
public enum NightVitalStatus: Equatable, Sendable {

    /// Inside the typical range.
    case withinRange

    /// Above the typical range.
    case aboveRange

    /// Below the typical range.
    case belowRange

    /// Too few recorded nights to know a typical range yet.
    case notEnoughNights
}
