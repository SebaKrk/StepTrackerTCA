//
//  NightVitalsSummary.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import Foundation

/// The one line that sums up all of last night's readings.
public enum NightVitalsSummary: Equatable, Sendable {

    /// Every vital sign that could be judged is inside its typical range.
    case allWithinRange

    /// Some of the vital signs that could be judged are outside their typical range.
    case outsideRange(count: Int, of: Int)

    /// No vital sign has a typical range yet.
    case notEnoughNights

    /// Nothing was recorded last night.
    case noReading
}
