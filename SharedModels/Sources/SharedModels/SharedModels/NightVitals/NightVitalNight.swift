//
//  NightVitalNight.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import Foundation

/// One vital sign's average over one night's sleep.
public struct NightVitalNight: Equatable, Identifiable, Sendable {

    /// The day the night ended on.
    public let date: Date

    /// Average over that night.
    public let value: Double

    /// Stable identity for charts.
    public var id: Date { date }

    /// Creates a night that ended on the given day.
    public init(date: Date, value: Double) {
        self.date = date
        self.value = value
    }
}
