//
//  NightVitalReading.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import Foundation

/// Last night's value of one vital sign, with the range it is judged against.
public struct NightVitalReading: Equatable, Identifiable, Sendable {

    /// Which vital sign this is.
    public let type: NightVitalType

    /// Average over last night, or `nil` when nothing was recorded.
    public let value: Double?

    /// The user's typical range, or `nil` while there are too few nights to know it.
    public let typicalRange: ClosedRange<Double>?

    /// The most recent nights with a reading, oldest first, ending with last night.
    public let nights: [NightVitalNight]

    /// Stable identity for lists.
    public var id: NightVitalType { type }

    /// Where `value` sits against `typicalRange`; `nil` without a value.
    public var status: NightVitalStatus? {
        guard let value else { return nil }
        guard let typicalRange else { return .notEnoughNights }

        let shown = type.displayed(value)

        if shown < type.displayed(typicalRange.lowerBound) { return .belowRange }
        if shown > type.displayed(typicalRange.upperBound) { return .aboveRange }

        return .withinRange
    }

    /// The night that ended on the same day as `date`, if there is one.
    public func night(endingOn date: Date, calendar: Calendar) -> NightVitalNight? {
        nights.first { calendar.isDate($0.date, inSameDayAs: date) }
    }

    /// Creates a reading of one vital sign for last night.
    public init(
        type: NightVitalType,
        value: Double?,
        typicalRange: ClosedRange<Double>?,
        nights: [NightVitalNight] = []
    ) {
        self.type = type
        self.value = value
        self.typicalRange = typicalRange
        self.nights = nights
    }
}
