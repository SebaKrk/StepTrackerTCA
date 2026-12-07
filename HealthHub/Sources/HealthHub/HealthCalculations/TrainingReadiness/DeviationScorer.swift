//
//  DeviationScorer.swift
//  HealthHub
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import Foundation
import SharedModels

/// Turns a deviation from the user's own norm into component points.
///
/// One rule for every signal measured against a baseline, so resting heart rate,
/// HRV and sleep cannot drift apart again. The deviation is counted in the
/// user's own standard deviations and mapped onto a continuous ramp: a day
/// inside the neutral band scores zero, and the points then grow evenly until
/// the full band earns the whole range — the same distance up and down.
struct DeviationScorer {

    // MARK: - Properties

    /// Deviation, in standard deviations, that still counts as the norm.
    let neutralBand = 0.5

    /// Deviation, in standard deviations, that earns the full range.
    let fullBand = 2.0

    /// Fewest baseline days a deviation can be trusted from.
    let minimumDayCount = 5

    // MARK: - API

    /// Scores a value against its baseline on a continuous ramp.
    ///
    /// - Parameters:
    ///   - label: Name of the signal and its day, built only for the debug log
    ///   - current: The measured value
    ///   - baseline: The user's norm for the signal, or `nil` when there is none
    ///   - maxPoints: Points the full band earns, in either direction
    ///   - higherIsBetter: Whether a value above the norm means better recovery
    ///   - minimumRelativeDeviation: Smallest deviation, as a fraction of the
    ///     mean, the baseline is allowed to claim
    /// - Returns: Points from `-maxPoints` to `maxPoints`
    func points(
        label: @autoclosure () -> String,
        current: Double,
        baseline: BaselineStatistics?,
        maxPoints: Int,
        higherIsBetter: Bool,
        minimumRelativeDeviation: Double
    ) -> Int {
        guard let baseline,
              baseline.dayCount >= minimumDayCount,
              baseline.mean > 0 else {
            #if DEBUG
            print("📐 [Readiness] \(label()): today \(String(format: "%.1f", current)), baseline too short (\(baseline?.dayCount ?? 0) days) → 0 pts")
            #endif
            return 0
        }

        // A run of near-identical days would otherwise turn any change into a full swing.
        let spread = max(
            baseline.standardDeviation,
            baseline.mean * minimumRelativeDeviation
        )

        let deviation = (current - baseline.mean) / spread

        // Converting a non-finite value to Int traps.
        guard deviation.isFinite else { return 0 }

        let signed = higherIsBetter ? deviation : -deviation

        let ramp = (abs(signed) - neutralBand) / (fullBand - neutralBand)
        let magnitude = min(max(ramp, 0), 1)
        let points = Int((magnitude * Double(maxPoints)).rounded())
        let signedPoints = signed < 0 ? -points : points

        #if DEBUG
        print(String(
            format: "📐 [Readiness] %@: today %.1f, baseline %.1f ± %.1f (%ld days), deviation %+.2f SD → %+ld pts",
            label(), current, baseline.mean, spread, baseline.dayCount, deviation, signedPoints
        ))
        #endif

        return signedPoints
    }
}
