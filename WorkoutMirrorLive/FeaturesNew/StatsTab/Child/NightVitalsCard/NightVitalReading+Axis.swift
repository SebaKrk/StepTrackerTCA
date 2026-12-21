//
//  NightVitalReading+Axis.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 21/12/2026.
//

import Foundation
import SharedModels

/// The numeric scale the range bar is drawn on.
extension NightVitalReading {

    /// Where `value` falls on the bar: 0 is its left end, 1 its right end; values off the scale stop at the ends.
    func axisFraction(of value: Double) -> Double? {
        guard let window = axisWindow else { return nil }

        return fraction(of: type.displayed(value), in: window)
    }

    /// The typical-range zone as fractions of the bar; `nil` without a range.
    var axisZone: ClosedRange<Double>? {
        guard let window = axisWindow, let range = displayedRange else { return nil }

        return fraction(of: range.lowerBound, in: window)...fraction(of: range.upperBound, in: window)
    }

    /// Labelled marks along the bar, each placed as a fraction of its width.
    var axisTicks: [(fraction: Double, label: String)] {
        guard let window = axisWindow, let values = tickValues(in: window) else { return [] }

        let digits = values.allSatisfy { $0 == $0.rounded() } ? 0 : 1

        return values.map { tick in
            (
                fraction: fraction(of: tick, in: window),
                label: tick.formatted(.number.precision(.fractionLength(digits)))
            )
        }
    }

    // MARK: - Helpers

    /// The typical range rounded the way the card shows it, so zone and status never disagree.
    private var displayedRange: ClosedRange<Double>? {
        typicalRange.map { type.displayed($0.lowerBound)...type.displayed($0.upperBound) }
    }

    /// The numbers the bar spans: the typical range plus half its width each side, never past the 100 % ceiling.
    private var axisWindow: ClosedRange<Double>? {
        guard let range = displayedRange else { return nil }

        let oneStep = 1 / pow(10, Double(type.fractionDigits))
        let margin = max((range.upperBound - range.lowerBound) / 2, oneStep)
        let upper = range.upperBound + margin

        return (range.lowerBound - margin)...(type == .oxygenSaturation ? max(range.upperBound, min(upper, 100)) : upper)
    }

    /// The first step, in order of preference, that puts two to five marks on the bar.
    private func tickValues(in window: ClosedRange<Double>) -> [Double]? {
        let steps: [Double] = [1, 2, 5, 10, 0.5, 0.1]

        for step in steps {
            let first = (window.lowerBound / step).rounded(.up)
            let last = (window.upperBound / step).rounded(.down)

            guard first <= last, (2...5).contains(Int(last - first) + 1) else { continue }

            return (Int(first)...Int(last)).map { Double($0) * step }
        }

        return nil
    }

    /// A number's place within the window, clamped to the bar.
    private func fraction(of number: Double, in window: ClosedRange<Double>) -> Double {
        min(max((number - window.lowerBound) / (window.upperBound - window.lowerBound), 0), 1)
    }
}
