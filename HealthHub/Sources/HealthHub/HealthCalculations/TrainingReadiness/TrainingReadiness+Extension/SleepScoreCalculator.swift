//
//  SleepScoreCalculator.swift
//  HealthHub
//
//  Created by Sebastian Sciuba on 29/09/2025.
//

import Foundation
import SharedModels

// MARK: - Sleep Quality Score Calculation

extension DefaultTrainingReadinessCalculator {

    /// Lowest long-term nightly average that still supports recovery.
    ///
    /// Below this the shortfall stops being a preference and starts being a debt.
    /// It never costs points — it only lets the app say so.
    static let minimumHealthySleepHours = 6.0

    /// Smallest spread, as a fraction of the mean, a sleep baseline may claim.
    static let minimumRelativeSleepDeviation = 0.04

    /// Calculates training readiness score from how the night compares with the
    /// user's own baseline.
    ///
    /// What the night actually was — measured, nothing recorded, no sleep at all,
    /// or a recording that stopped early — is decided by `NightMeasurementResolver`.
    /// This function only turns hours into points.
    ///
    /// - Parameter day: The readiness day being calculated
    /// - Returns: `TrainingComponentScore` with sleep contribution, or `nil` if data unavailable
    /// - Throws: HealthKit errors if data access fails
    ///
    /// ## Scoring Logic
    /// Entirely relative to the user's own baseline, and continuous in the
    /// user's own standard deviations — see `DeviationScorer`. From 0 points
    /// inside the neutral band to ±15 at the full band.
    ///
    /// Chronic short sleep deliberately does not show up here: it is a habit,
    /// not today's recovery, and `longTermValue` reports it instead.
    func calculateSleepScore(
        for day: ReadinessDay,
        baselineWindows: [ClosedRange<Date>],
        includesLongTermTrends: Bool = true
    ) async throws -> TrainingComponentScore? {
        let measurement = try await nightMeasurementResolver.resolve(for: day)

        let currentHours: Double

        switch measurement {
        case let .measured(hours):
            currentHours = hours

        case .noSleep, .notWorn, .truncated:
            // No sleep in Health is not proof of no sleep: the Watch may not track it,
            // or the night may not have synced. Better missing than a made-up zero.
            return nil
        }

        let baselineSleep = try await sleepDataManager.getSleepBaseline(
            in: baselineWindows,
            takingFirst: baselineDayCount
        )

        let score = deviationScorer.points(
            label: "Sleep \(day.dayStart.formatted(date: .numeric, time: .omitted))",
            current: currentHours,
            baseline: baselineSleep,
            maxPoints: 15,
            higherIsBetter: true,
            minimumRelativeDeviation: Self.minimumRelativeSleepDeviation
        )

        // Separate from the baseline on purpose: the baseline says what is normal
        // for this user, and a purely differential score therefore cannot notice
        // that the norm itself is too low. This window can.
        //
        // Skipped during a rebuild: only the current day displays it, no column
        // stores it, and asking for it there reads sixty nights per rebuilt day
        // to discard every answer.
        let longTermSleep = includesLongTermTrends
            ? try await sleepDataManager.getAverageSleepHours(
                in: TrainingReadinessTimeWindows.previousNights(
                    count: longTermSleepNightCount,
                    before: day,
                    calendar: calendar
                ),
                takingFirst: longTermSleepNightCount
            )
            : nil

        return TrainingComponentScore(
            score: score,
            currentValue: currentHours,
            baselineValue: baselineSleep?.mean,
            // The only readiness unit that differs between languages (bpm/ms/kcal
            // are universal) — resolved against the app bundle at display time.
            unit: String(localized: "hours"),
            minScore: -15,
            maxScore: 15,
            timestamp: day.wakeTime,
            longTermValue: longTermSleep?.value,
            longTermMinimum: Self.minimumHealthySleepHours
        )
    }
}
