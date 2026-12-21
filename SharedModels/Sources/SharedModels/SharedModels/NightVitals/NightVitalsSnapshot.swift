//
//  NightVitalsSnapshot.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import Foundation

/// Last night's readings, one per vital sign, in `NightVitalType.allCases` order.
public struct NightVitalsSnapshot: Equatable, Sendable {

    /// One reading per vital sign.
    public let readings: [NightVitalReading]

    /// The readings that have a value; a vital sign the watch did not record is left out.
    public var measured: [NightVitalReading] {
        readings.filter { $0.value != nil }
    }

    /// One line that sums up the readings.
    public var summary: NightVitalsSummary {
        let judged = readings.compactMap(\.status).filter { $0 != .notEnoughNights }
        let outside = judged.filter { $0 == .aboveRange || $0 == .belowRange }.count

        if judged.isEmpty {
            let isLearning = readings.contains { $0.status == .notEnoughNights }

            return isLearning ? .notEnoughNights : .noReading
        }

        if outside == 0 { return .allWithinRange }

        return .outsideRange(count: outside, of: judged.count)
    }

    /// Creates a snapshot of one reading per vital sign.
    public init(readings: [NightVitalReading]) {
        self.readings = readings
    }
}
