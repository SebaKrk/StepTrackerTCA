//
//  RestingHeartRateScoreCalculator.swift
//  HealthHub
//
//  Created by Sebastian Sciuba on 29/09/2025.
//

import Foundation
import SharedModels

// MARK: - Resting Heart Rate Score Calculation

extension DefaultTrainingReadinessCalculator {

    /// Smallest spread, as a fraction of the mean, a resting heart rate baseline may claim.
    static let minimumRelativeRestingHeartRateDeviation = 0.02

    /// Calculates training readiness score based on resting heart rate data.
    ///
    /// Compares the last closed day's resting heart rate against a baseline to
    /// determine cardiovascular recovery status. Lower RHR relative to baseline
    /// indicates better recovery and training readiness.
    ///
    /// ## Time Windows
    /// - Current: the whole calendar day before the readiness day — the Watch writes
    ///   resting heart rate as a per-day aggregate stamped with that day's start,
    ///   not as a measurement taken during the night
    /// - Baseline: the same whole-day window, the days with data drawn from the 49
    ///   preceding days, starting two days back so the measured day is excluded
    ///
    /// - Parameter day: The readiness day being calculated
    /// - Returns: `TrainingComponentScore` with RHR contribution, or `nil` if data unavailable
    /// - Throws: HealthKit errors if data access fails
    ///
    /// ## Scoring Logic
    /// Continuous, in the user's own standard deviations — see `DeviationScorer`.
    /// From 0 points inside the neutral band to ±15 at the full band, with a
    /// lower heart rate counting as the better direction.
    func calculateRestingHeartRateScore(for day: ReadinessDay) async throws -> TrainingComponentScore? {
        let window = TrainingReadinessTimeWindows.restingHeartRateWindow(
            for: day,
            calendar: calendar
        )

        guard let currentRHR = try await personalDataManager.getRestingHeartRate(in: window) else {
            return nil
        }

        // `skipping: 1` because the measured value is already yesterday's
        // aggregate — without it the day would sit inside its own baseline.
        let baselineWindows = TrainingReadinessTimeWindows.previousDays(
            count: baselinePoolDays,
            before: day,
            skipping: 1,
            calendar: calendar
        )
        let baselineRHR = try await personalDataManager.getRestingHeartRateBaseline(
            in: baselineWindows,
            takingFirst: baselineDayCount
        )

        let score = deviationScorer.points(
            label: "Resting HR \(day.dayStart.formatted(date: .numeric, time: .omitted))",
            current: currentRHR.value,
            baseline: baselineRHR,
            maxPoints: 15,
            higherIsBetter: false,
            minimumRelativeDeviation: Self.minimumRelativeRestingHeartRateDeviation
        )

        return TrainingComponentScore(
            score: score,
            currentValue: currentRHR.value,
            baselineValue: baselineRHR?.mean,
            unit: "bpm",
            minScore: -15,
            maxScore: 15,
            timestamp: currentRHR.date
        )
    }
}
