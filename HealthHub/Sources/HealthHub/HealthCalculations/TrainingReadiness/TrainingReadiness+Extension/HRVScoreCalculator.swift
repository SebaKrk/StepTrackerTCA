//
//  HRVScoreCalculator.swift
//  HealthHub
//
//  Created by Sebastian Sciuba on 29/09/2025.
//

import Foundation
import SharedModels

// MARK: - Heart Rate Variability Score Calculation

extension DefaultTrainingReadinessCalculator {

    /// Smallest spread, as a fraction of the mean, an HRV baseline may claim.
    static let minimumRelativeHRVDeviation = 0.05

    /// Calculates training readiness score based on heart rate variability data.
    ///
    /// Compares the night's HRV against the user's baseline to assess autonomic
    /// nervous system balance and recovery. Higher HRV relative to baseline
    /// indicates better parasympathetic activity and training readiness.
    ///
    /// - Parameter day: The readiness day being calculated
    /// - Returns: `TrainingComponentScore` with HRV contribution, or `nil` if data unavailable
    /// - Throws: HealthKit errors if data access fails
    ///
    /// ## Scoring Logic
    /// Continuous, in the user's own standard deviations — see `DeviationScorer`.
    /// From 0 points inside the neutral band to ±15 at the full band.
    func calculateHRVScore(
        for day: ReadinessDay,
        baselineWindows: [ClosedRange<Date>]
    ) async throws -> TrainingComponentScore? {
        let window = TrainingReadinessTimeWindows.nightWindow(for: day)

        guard let currentHRV = try await personalDataManager.getHRV(in: window) else {
            return nil
        }

        let baselineHRV = try await personalDataManager.getHRVBaseline(
            in: baselineWindows,
            takingFirst: baselineDayCount
        )

        let score = deviationScorer.points(
            label: "HRV \(day.dayStart.formatted(date: .numeric, time: .omitted))",
            current: currentHRV.value,
            baseline: baselineHRV,
            maxPoints: 15,
            higherIsBetter: true,
            minimumRelativeDeviation: Self.minimumRelativeHRVDeviation
        )

        return TrainingComponentScore(
            score: score,
            currentValue: currentHRV.value,
            baselineValue: baselineHRV?.mean,
            unit: "ms",
            minScore: -15,
            maxScore: 15,
            timestamp: currentHRV.date
        )
    }
}
