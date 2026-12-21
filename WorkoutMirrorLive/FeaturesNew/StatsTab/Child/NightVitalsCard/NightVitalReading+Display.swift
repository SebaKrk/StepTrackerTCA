//
//  NightVitalReading+Display.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import Foundation
import SharedModels
import SwiftUI

/// How the app shows where a reading sits against the typical range.
extension NightVitalReading {

    /// Icons borrowed from the readiness tiles; here an arrow means unlike usual, not an effect on the score.
    var statusIcon: String {
        switch status {
        case .withinRange: return "equal.circle"
        case .aboveRange: return "arrow.up.circle"
        case .belowRange: return "arrow.down.circle"
        case .notEnoughNights, nil: return "minus.circle"
        }
    }

    /// Green for as usual, mint for above, orange for below, grey when there is nothing to judge.
    var statusColor: Color {
        switch status {
        case .withinRange: return .green
        case .aboveRange: return .mint
        case .belowRange: return .orange
        case .notEnoughNights, nil: return .gray
        }
    }

    /// The status in one short word for the narrow columns; `nil` when there is nothing to judge.
    var statusWord: String? {
        switch status {
        case .withinRange:
            return String(localized: "In range", bundle: .main)
        case .aboveRange:
            return String(localized: "Above", bundle: .main)
        case .belowRange:
            return String(localized: "Below", bundle: .main)
        case .notEnoughNights, nil:
            return nil
        }
    }

    /// The status in words.
    var statusTitle: String {
        switch status {
        case .withinRange:
            return String(localized: "Within your typical range", bundle: .main)
        case .aboveRange:
            return String(localized: "Above your typical range", bundle: .main)
        case .belowRange:
            return String(localized: "Below your typical range", bundle: .main)
        case .notEnoughNights:
            return String(localized: "Typical range after 7 nights", bundle: .main)
        case nil:
            return String(localized: "No reading last night", bundle: .main)
        }
    }

    /// The value as shown, or a dash when nothing was recorded.
    var valueText: String {
        guard let value else { return "–" }

        return type.formatted(value)
    }

    /// The typical range with its unit; empty until there is a range.
    var rangeText: String {
        guard let typicalRange else { return "" }

        let lower = type.formatted(typicalRange.lowerBound)
        let upper = type.formatted(typicalRange.upperBound)

        return "\(lower)–\(upper) \(type.unit)"
    }

    /// The span a chart covers: whole days, so a point drawn at the middle of its day is never clipped.
    func chartDomain(calendar: Calendar) -> ClosedRange<Date>? {
        guard nights.count >= 2,
              let first = nights.first?.date,
              let last = nights.last?.date,
              let end = calendar.date(byAdding: .day, value: 1, to: last) else {
            return nil
        }

        return first...end
    }
}
