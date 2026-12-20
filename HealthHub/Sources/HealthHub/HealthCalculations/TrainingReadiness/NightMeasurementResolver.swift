//
//  NightMeasurementResolver.swift
//  HealthHub
//
//  Created by Sebastian Ściuba on 09/11/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// Decides what a night's recording says before anything scores it.
///
/// Sits beside `ReadinessDayResolver`, which answers "which day", and
/// `SleepSessionBuilder`, which answers "which session". This one answers "what
/// happened" — a question that needs heart rate as well as sleep, and therefore
/// does not belong in a component calculator whose job is arithmetic on hours.
struct NightMeasurementResolver {

    // MARK: - Dependency

    @Dependency(\.sleepDataManager) var sleepDataManager
    @Dependency(\.personalDataManager) var personalDataManager

    // MARK: - Properties

    /// How long heart rate must cover the night to prove the Watch was worn.
    private let minimumNightCoverage: TimeInterval = 4 * 60 * 60

    /// How close to a session's end heart rate must stop to look truncated.
    private let truncationGrace: TimeInterval = 30 * 60

    /// How much unmeasured night must follow for truncation to be the likely cause.
    private let minimumTruncationGap: TimeInterval = 2 * 60 * 60

    // MARK: - API

    /// Resolves what the night's recording says.
    ///
    /// - Parameter day: The readiness day being calculated
    /// - Returns: The measurement, or why there is none
    /// - Throws: HealthKit errors if data access fails
    func resolve(for day: ReadinessDay) async throws -> NightMeasurement {
        guard let night = try await recordedNight(for: day) else {
            return try await wasWornThroughout(day) ? .noSleep : .notWorn
        }

        if let session = night.session, try await isTruncated(session: session, within: day) {
            return .truncated
        }

        return .measured(hours: night.hours)
    }

    /// Resolves the hours slept when the night was measured, without saying why it was not.
    ///
    /// Skips the worn check: no sleep, not worn and truncated all mean "no value" to a
    /// caller that only wants hours, so that heart-rate query would change nothing.
    ///
    /// - Parameter day: The readiness day being calculated
    /// - Returns: The hours, or `nil` when the night has no usable measurement
    /// - Throws: HealthKit errors if data access fails
    func measuredHours(for day: ReadinessDay) async throws -> Double? {
        guard let night = try await recordedNight(for: day) else {
            return nil
        }

        if let session = night.session, try await isTruncated(session: session, within: day) {
            return nil
        }

        return night.hours
    }

    // MARK: - Private Methods

    /// The sleep recorded for the night, with the session it came from when there is one.
    private func recordedNight(
        for day: ReadinessDay
    ) async throws -> (hours: Double, session: SleepSession?)? {
        if let session = day.sleepSession, session.asleepHours > 0 {
            return (session.asleepHours, session)
        }

        guard let measured = try await sleepDataManager.getAverageSleepHours(
            in: [day.nightWindow],
            takingFirst: 1
        ), measured.value > 0 else {
            return nil
        }

        return (measured.value, nil)
    }

    /// Whether heart rate covers enough of the night to prove the Watch was worn.
    private func wasWornThroughout(_ day: ReadinessDay) async throws -> Bool {
        guard let coverage = try await personalDataManager.heartRateCoverage(
            in: day.nightWindow
        ) else {
            return false
        }

        return coverage.covered >= minimumNightCoverage
    }

    /// Whether the recording appears to have stopped rather than the night ended.
    ///
    /// Two things have to hold together: heart rate stops when the session does,
    /// and a meaningful stretch of night follows with nothing in it. On a normal
    /// morning heart rate also stops at the session's end, but there is no night
    /// left after it — which is what tells the two apart.
    private func isTruncated(
        session: SleepSession,
        within day: ReadinessDay
    ) async throws -> Bool {
        guard let coverage = try await personalDataManager.heartRateCoverage(
            in: day.nightWindow
        ) else {
            return false
        }

        let stoppedWithSession = abs(
            coverage.lastSample.timeIntervalSince(session.end)
        ) <= truncationGrace

        let unmeasuredAfter = day.nightWindow.upperBound.timeIntervalSince(session.end)

        return stoppedWithSession && unmeasuredAfter >= minimumTruncationGap
    }
}
