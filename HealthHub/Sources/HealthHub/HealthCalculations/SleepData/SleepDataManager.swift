//
//  SleepDataManager.swift
//  HealthHub
//
//  Created by Sebastian Sciuba on 29/09/2025.
//

import Foundation
import SharedModels

/// A protocol defining methods for retrieving sleep data from HealthKit.
///
/// `SleepDataManager` provides a standardized interface for accessing sleep-related
/// health information stored in Apple's HealthKit framework. It focuses on retrieving
/// sleep duration data needed for training readiness calculations.
///
/// ## Overview
/// Callers pass the windows they want read. Readiness derives those windows from
/// an actual sleep session, so the protocol must not assume fixed clock hours of
/// its own — that assumption is what made the score depend on the time of day.
///
/// ## Usage
/// ```swift
/// let sleepManager = DefaultSleepDataManager()
///
/// // Raw intervals, to reconstruct the night
/// let intervals = try await sleepManager.getSleepIntervals(in: searchStart...now)
///
/// // Baseline across the preceding nights
/// if let average = try await sleepManager.getAverageSleepHours(in: nightWindows, takingFirst: 7) {
///     print("Average sleep: \(average.value) hours")
/// }
/// ```
public protocol SleepDataManager: Sendable {
    
    /// Retrieves raw asleep intervals within a window.
    ///
    /// Returns the intervals themselves rather than a total, so the caller can
    /// reconstruct where one night ends and the next begins. Awake and in-bed
    /// periods are excluded; duplicates from device sync are not, and are the
    /// caller's to merge.
    ///
    /// - Parameter window: Range to read intervals from
    /// - Returns: Asleep intervals overlapping the window, in no guaranteed order
    /// - Throws: HealthKit errors if data access fails
    func getSleepIntervals(in window: ClosedRange<Date>) async throws -> [SleepSessionBuilder.Interval]

    /// Retrieves average sleep duration across the given night windows.
    ///
    /// Only nights with data contribute to the average, so a missing night lowers
    /// the sample count rather than the mean.
    ///
    /// - Parameters:
    ///   - windows: One range per night to average over, newest first
    ///   - count: How many windows with data are enough; extras are a reserve the
    ///     averaging falls back on when recent ones are empty
    /// - Returns: A `HealthKitData` object containing average sleep in hours, or `nil` if unavailable
    /// - Throws: HealthKit errors if data access fails
    ///
    /// ## Example
    /// ```swift
    /// let windows = TrainingReadinessTimeWindows.previousNights(count: 49, before: day)
    /// let baseline = try await getAverageSleepHours(in: windows, takingFirst: 7)
    /// ```
    func getAverageSleepHours(
        in windows: [ClosedRange<Date>],
        takingFirst count: Int
    ) async throws -> HealthKitData?

    /// Retrieves the sleep duration baseline across the given night windows.
    ///
    /// Same nights and the same rules as `getAverageSleepHours`, with the spread
    /// of those nights alongside their mean.
    ///
    /// - Parameters:
    ///   - windows: One range per night to describe, newest first
    ///   - count: How many windows with data are enough; extras are a reserve the
    ///     baseline falls back on when recent ones are empty
    /// - Returns: Mean and deviation of nightly sleep in hours, or `nil` if unavailable
    /// - Throws: HealthKit errors if data access fails
    func getSleepBaseline(
        in windows: [ClosedRange<Date>],
        takingFirst count: Int
    ) async throws -> BaselineStatistics?

    /// Returns each day's night session across a range, keyed by the day it ended.
    ///
    /// One query for the whole range. A baseline for a signal sampled during sleep
    /// has to be shaped like the measured night — a session, not a clock window —
    /// and one query per night does not scale to a 49-night pool or a rebuild.
    ///
    /// - Parameters:
    ///   - window: Range covering every day to resolve
    ///   - calendar: Calendar used to resolve day boundaries
    /// - Returns: Day start to the night session that ended on that day
    /// - Throws: HealthKit errors if data access fails
    func nightSessions(
        in window: ClosedRange<Date>,
        calendar: Calendar
    ) async throws -> [Date: SleepSession]
}
