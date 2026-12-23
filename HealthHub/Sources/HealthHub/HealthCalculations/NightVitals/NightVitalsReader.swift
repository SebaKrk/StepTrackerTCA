//
//  NightVitalsReader.swift
//  HealthHub
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import ComposableArchitecture
@preconcurrency import HealthKit
import SharedModels

/// Reads last night's vitals for display; nothing here feeds the readiness score.
struct NightVitalsReader {

    // MARK: - Dependency

    /// Reads the sleep sessions the nights are built from.
    @Dependency(\.sleepDataManager) var sleepDataManager

    /// Resolves calendar day boundaries.
    @Dependency(\.calendar) var calendar

    // MARK: - Properties

    /// Nights before last night that are searched for earlier readings.
    private static let poolNightCount = 49

    /// Most recent nights with a reading that the typical range is built from.
    private static let baselineNightCount = 28

    /// Fewest nights a typical range can be shown from; the number Apple uses.
    private static let minimumNightCount = 7

    /// How far before a night a sample may start and still describe it.
    private static let samplePadding: TimeInterval = 3 * 60 * 60

    /// Most recent nights, last night included, that the detail chart draws.
    private static let chartNightCount = 14

    /// Where the samples come from.
    private let sampleSource: any QuantitySampleSource

    // MARK: - Lifecycle

    /// Creates a reader that takes its samples from the given source.
    init(sampleSource: any QuantitySampleSource = HealthStoreSampleSource()) {
        self.sampleSource = sampleSource
    }

    // MARK: - API

    /// Reads last night's vitals against the user's typical range.
    func read() async throws -> NightVitalsOutcome {
        guard let day = try await ReadinessDayResolver().resolve() else {
            return .awaitingSleepData
        }

        // Without a session the night is a clock window that also covers waking hours, which skews oxygen.
        guard day.sleepSession != nil else {
            return .noData
        }

        let lastNight = day.nightWindow
        let earlierNights = try await earlierNightWindows(before: day)
        let source = sampleSource
        let calendar = self.calendar

        let outcomes = await withTaskGroup(of: (NightVitalType, Result<NightVitalReading, any Error>).self) { group in
            for type in NightVitalType.allCases {
                group.addTask {
                    do {
                        let reading = try await Self.reading(
                            of: type,
                            lastNight: lastNight,
                            earlierNights: earlierNights,
                            calendar: calendar,
                            source: source
                        )

                        return (type, .success(reading))
                    } catch {
                        return (type, .failure(error))
                    }
                }
            }

            var collected: [(NightVitalType, Result<NightVitalReading, any Error>)] = []

            for await outcome in group {
                collected.append(outcome)
            }

            return collected
        }

        try Task.checkCancellation()

        let ordered = try Self.readings(from: outcomes)

        guard ordered.contains(where: { $0.value != nil }) else {
            return .noData
        }

        return .ready(NightVitalsSnapshot(readings: ordered))
    }

    // MARK: - Private Methods

    /// One reading per vital sign in order; a failed read counts as not recorded, unless no other read has a value.
    private static func readings(
        from outcomes: [(NightVitalType, Result<NightVitalReading, any Error>)]
    ) throws -> [NightVitalReading] {
        let outcomeByType = Dictionary(uniqueKeysWithValues: outcomes)

        var readings: [NightVitalReading] = []
        var failures: [any Error] = []

        for type in NightVitalType.allCases {
            switch outcomeByType[type] {
            case let .success(reading):
                readings.append(reading)
            case let .failure(error):
                failures.append(error)
                readings.append(NightVitalReading(type: type, value: nil, typicalRange: nil))
            case nil:
                break
            }
        }

        // Nothing to show and a read failed: let the card keep what it has instead of hiding it.
        if readings.allSatisfy({ $0.value == nil }), let firstFailure = failures.first {
            throw firstFailure
        }

        return readings
    }

    /// The sleep session of each night before the readiness day, newest first.
    private func earlierNightWindows(before day: ReadinessDay) async throws -> [ClosedRange<Date>] {
        guard let oldestDayStart = calendar.date(
            byAdding: .day,
            value: -Self.poolNightCount,
            to: day.dayStart
        ), let searchStart = calendar.date(byAdding: .day, value: -1, to: oldestDayStart) else {
            return []
        }

        // Stops where last night begins, so a half-read last night cannot pass for an earlier one.
        let sessions = try await sleepDataManager.nightSessions(
            in: searchStart...max(searchStart, day.nightWindow.lowerBound),
            calendar: calendar
        )

        return (1...Self.poolNightCount).compactMap { dayOffset in
            calendar.date(byAdding: .day, value: -dayOffset, to: day.dayStart)
                .map { calendar.startOfDay(for: $0) }
                .flatMap { sessions[$0] }
                .map { $0.start...$0.end }
        }
    }

    /// Builds one vital sign's reading: last night's value and the range it is judged by.
    private static func reading(
        of type: NightVitalType,
        lastNight: ClosedRange<Date>,
        earlierNights: [ClosedRange<Date>],
        calendar: Calendar,
        source: any QuantitySampleSource
    ) async throws -> NightVitalReading {
        let oldest = earlierNights.last?.lowerBound ?? lastNight.lowerBound
        let span = oldest.addingTimeInterval(-samplePadding)...lastNight.upperBound

        let samples = try await source.quantitySamples(of: type.quantityType, covering: [span])
        let index = NightVitalSampleIndex(samples)

        let value = average(of: type, in: lastNight, index: index)

        let earlier = earlierNights.compactMap { night in
            average(of: type, in: night, index: index).map {
                NightVitalNight(date: calendar.startOfDay(for: night.upperBound), value: $0)
            }
        }

        // `earlier` is newest first; the chart wants its window oldest first, ending with last night.
        var chartNights = Array(earlier.prefix(chartNightCount - 1).reversed())

        if let value {
            chartNights.append(
                NightVitalNight(date: calendar.startOfDay(for: lastNight.upperBound), value: value)
            )
        }

        return NightVitalReading(
            type: type,
            value: value,
            typicalRange: typicalRange(of: type, from: earlier.map(\.value)),
            nights: chartNights
        )
    }

    /// The mean of the samples that overlap a night, or `nil` if none do.
    private static func average(
        of type: NightVitalType,
        in night: ClosedRange<Date>,
        index: NightVitalSampleIndex
    ) -> Double? {
        let values = index.samples(overlapping: night).map { type.value(of: $0) }

        guard !values.isEmpty else { return nil }

        return values.reduce(0, +) / Double(values.count)
    }

    /// The user's typical range from their recent nights (newest first), or `nil` if there are too few.
    private static func typicalRange(
        of type: NightVitalType,
        from nightlyValues: [Double]
    ) -> ClosedRange<Double>? {
        // Mean ± 1 SD: inferred from another app's ranges, not a published formula.
        guard nightlyValues.count >= minimumNightCount,
              let baseline = BaselineStatistics(
                  dailyValues: Array(nightlyValues.prefix(baselineNightCount))
              ) else {
            return nil
        }

        let lower = baseline.mean - baseline.standardDeviation
        let upper = baseline.mean + baseline.standardDeviation

        // A saturation above the usual is never a concern, so its zone runs up to the 100 % ceiling.
        return lower...(type == .oxygenSaturation ? 100 : upper)
    }
}
