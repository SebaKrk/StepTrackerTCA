//
//  ReadinessDayMeasurements.swift
//  HealthHub
//
//  Created by Sebastian Ściuba.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// Reads the four measurements a readiness day is judged by.
///
/// The score calculators and the history charts both ask here, so a day's number is
/// computed in exactly one place and cannot drift between the two screens.
struct ReadinessDayMeasurements {

    // MARK: - Dependency

    /// Reads the personal metrics.
    @Dependency(\.personalDataManager) var personalDataManager

    /// Resolves calendar day boundaries.
    @Dependency(\.calendar) var calendar

    // MARK: - API

    /// Average heart rate variability over the night's sleep window.
    ///
    /// - Parameter day: The readiness day being measured
    /// - Returns: The average, or `nil` without readings in the window
    /// - Throws: HealthKit errors if data access fails
    func hrv(for day: ReadinessDay) async throws -> HealthKitData? {
        try await personalDataManager.getHRV(in: TrainingReadinessTimeWindows.nightWindow(for: day))
    }

    /// Resting heart rate of the calendar day before `day`.
    ///
    /// - Parameter day: The readiness day being measured
    /// - Returns: The reading, or `nil` if that day has none
    /// - Throws: HealthKit errors if data access fails
    func restingHeartRate(for day: ReadinessDay) async throws -> HealthKitData? {
        let window = TrainingReadinessTimeWindows.restingHeartRateWindow(
            for: day,
            calendar: calendar
        )

        return try await personalDataManager.getRestingHeartRate(in: window)
    }

    /// Hours asleep on the night that ended `day`.
    ///
    /// - Parameter day: The readiness day being measured
    /// - Returns: The hours when the night was measured; `nil` for no sleep, not worn or truncated
    /// - Throws: HealthKit errors if data access fails
    func sleepHours(for day: ReadinessDay) async throws -> Double? {
        // Missing beats a made-up zero: the Watch may not track sleep, or the night may not have synced.
        try await NightMeasurementResolver().measuredHours(for: day)
    }

    /// Active energy burned on the calendar day before `day`.
    ///
    /// - Parameter day: The readiness day being measured
    /// - Returns: The total, or `nil` if that day burned nothing
    /// - Throws: HealthKit errors if data access fails
    func activeEnergy(for day: ReadinessDay) async throws -> HealthKitData? {
        guard let window = TrainingReadinessTimeWindows.previousDay(for: day, calendar: calendar) else {
            return nil
        }

        return try await personalDataManager.getActiveEnergy(in: window)
    }

    /// The calendar day a resting heart rate or active energy reading describes.
    ///
    /// - Parameter day: The readiness day being measured
    /// - Returns: The day before `day`, or `nil` if it cannot be built
    func describedDay(for day: ReadinessDay) -> Date? {
        TrainingReadinessTimeWindows.previousDay(for: day, calendar: calendar)?.lowerBound
    }
}
