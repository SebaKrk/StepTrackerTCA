//
//  NightVitalType.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import Foundation

/// A vital sign the watch records while the user sleeps.
public enum NightVitalType: String, CaseIterable, Sendable {

    /// Breaths per minute.
    case respiratoryRate

    /// Blood oxygen saturation.
    case oxygenSaturation

    /// Wrist skin temperature.
    case wristTemperature

    /// SF Symbol shown next to the name.
    public var icon: String {
        switch self {
        case .respiratoryRate: return "lungs.fill"
        case .oxygenSaturation: return "drop.fill"
        case .wristTemperature: return "thermometer.medium"
        }
    }

    /// Unit written beside the value; the same in every language.
    public var unit: String {
        switch self {
        case .respiratoryRate: return "/min"
        case .oxygenSaturation: return "%"
        case .wristTemperature: return "°C"
        }
    }

    /// Digits shown after the decimal point.
    public var fractionDigits: Int {
        switch self {
        case .respiratoryRate: return 1
        case .oxygenSaturation: return 0
        case .wristTemperature: return 1
        }
    }

    /// Rounds a value to the precision the card shows, so status never contradicts the figures on screen.
    public func displayed(_ value: Double) -> Double {
        let factor = pow(10, Double(fractionDigits))

        return (value * factor).rounded() / factor
    }

    /// Formats a value the way the card shows it.
    public func formatted(_ value: Double) -> String {
        displayed(value).formatted(.number.precision(.fractionLength(fractionDigits)))
    }
}
