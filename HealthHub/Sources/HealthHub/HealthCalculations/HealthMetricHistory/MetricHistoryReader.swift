//
//  MetricHistoryReader.swift
//  HealthHub
//
//  Created by Sebastian Ściuba.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// Reads a metric's chart history from the same measurements the cards show.
///
/// Every point is the value `ReadinessDayMeasurements` gives for that day, so a chart
/// point and the card it belongs to cannot disagree.
struct MetricHistoryReader {

    // MARK: - Dependency

    /// Resolves day boundaries.
    @Dependency(\.calendar) var calendar

    /// Supplies the current moment.
    @Dependency(\.date) var date

    // MARK: - Properties

    /// Where the readings are read from.
    private let sampleSource: any QuantitySampleSource & SleepSampleSource

    // MARK: - Lifecycle

    /// Creates a reader.
    ///
    /// - Parameter sampleSource: Where the readings come from, HealthKit unless a caller says otherwise
    init(sampleSource: any QuantitySampleSource & SleepSampleSource = HealthStoreSampleSource()) {
        self.sampleSource = sampleSource
    }

    // MARK: - API

    /// Reads one point per day that has a measurement, oldest first.
    ///
    /// Heart rate variability and sleep describe the night that ended on the day, so they
    /// are dated that day and skipped until the end of their night window. Resting heart rate
    /// and active energy describe the whole day before, so they are dated that day and the
    /// newest point is yesterday. A day without a measurement is a gap, never an older value.
    ///
    /// - Parameters:
    ///   - metric: The metric to read
    ///   - days: How many days the chart spans
    /// - Returns: The points, oldest first
    /// - Throws: HealthKit errors if data access fails, or `CancellationError`
    func fetch(_ metric: HealthMetricType, days: Int) async throws -> [HistoricalDataPoint] {
        guard days > 0 else {
            return []
        }

        let now = date.now
        let today = calendar.startOfDay(for: now)

        // Reaches two days before the oldest point and to the end of today, so no day falls through to a live read.
        guard let prefetchStart = calendar.date(byAdding: .day, value: -(days + 2), to: today),
              let prefetchEnd = calendar.date(byAdding: .day, value: 1, to: today) else {
            return []
        }

        let prefetched = try await PrefetchedHealthSamples.covering(
            prefetchStart...prefetchEnd,
            reading: sampleSource
        )

        return try await withDependencies {
            $0.personalDataManager = DefaultPersonalDataManager(sampleSource: prefetched)
            $0.sleepDataManager = DefaultSleepDataManager(sampleSource: prefetched)
        } operation: {
            try await points(for: metric, dayCount: days, endingOn: today, now: now)
        }
    }

    // MARK: - Private Methods

    /// Walks the days from the oldest to `today` and collects the ones with a measurement.
    ///
    /// Split from `fetch` so the loop runs inside the overridden dependencies rather than
    /// resolving them before the override is in place.
    private func points(
        for metric: HealthMetricType,
        dayCount: Int,
        endingOn today: Date,
        now: Date
    ) async throws -> [HistoricalDataPoint] {
        let resolver = ReadinessDayResolver()
        let measurements = ReadinessDayMeasurements()

        var points: [HistoricalDataPoint] = []

        // Sequential on purpose: a task group over a year floods HealthKit without saving time.
        for offset in (0..<dayCount).reversed() {
            try Task.checkCancellation()

            guard let dayStart = calendar.date(byAdding: .day, value: -offset, to: today),
                  let day = try await resolver.resolve(forDayStartingAt: dayStart),
                  let point = try await historicalPoint(
                      for: metric,
                      day: day,
                      now: now,
                      measurements: measurements
                  ) else {
                continue
            }

            points.append(point)
        }

        return points
    }

    /// The chart point for one readiness day, or `nil` when that day has no measurement.
    private func historicalPoint(
        for metric: HealthMetricType,
        day: ReadinessDay,
        now: Date,
        measurements: ReadinessDayMeasurements
    ) async throws -> HistoricalDataPoint? {
        switch metric {
        case .hrv:
            guard day.nightWindow.upperBound <= now,
                  let data = try await measurements.hrv(for: day) else {
                return nil
            }

            return HistoricalDataPoint(date: day.dayStart, value: data.value)

        case .sleep:
            guard day.nightWindow.upperBound <= now,
                  let hours = try await measurements.sleepHours(for: day) else {
                return nil
            }

            return HistoricalDataPoint(date: day.dayStart, value: hours)

        case .rhr:
            guard let data = try await measurements.restingHeartRate(for: day),
                  let describedDay = measurements.describedDay(for: day) else {
                return nil
            }

            return HistoricalDataPoint(date: describedDay, value: data.value)

        case .activity:
            guard let data = try await measurements.activeEnergy(for: day),
                  let describedDay = measurements.describedDay(for: day) else {
                return nil
            }

            return HistoricalDataPoint(date: describedDay, value: data.value)
        }
    }
}
