//
//  DefaultTrainingReadinessCalculator.swift
//  HealthHub
//
//  Created by Sebastian Sciuba on 28/09/2025.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// Default readiness calculator.
///
/// A value type: it holds only injected dependencies and no mutable state, so it
/// is `Sendable` on its own terms rather than by an `@unchecked` promise.
public struct DefaultTrainingReadinessCalculator: TrainingReadinessCalculator {

    // MARK: - Dependency

    @Dependency(\.personalDataManager) var personalDataManager
    @Dependency(\.sleepDataManager) var sleepDataManager
    @Dependency(\.readinessHistoryClient) var readinessHistoryClient
    @Dependency(\.authorizationManager) var authorizationManager
    @Dependency(\.date) var date
    @Dependency(\.calendar) var calendar

    // MARK: - Properties

    /// How many days with data a baseline takes at most.
    ///
    /// Four weeks, so the spread of the baseline is a stable measure of the user.
    let baselineDayCount = 28

    /// How far back to look for those days.
    ///
    /// A gap does not shrink the baseline, it only reaches further back.
    let baselinePoolDays = 49

    /// Turns a deviation from the baseline into component points.
    let deviationScorer = DeviationScorer()

    /// Resolves which day is being scored, and whether it can be scored yet.
    ///
    /// Built per call so its own dependencies resolve in the caller's context.
    private var dayResolver: ReadinessDayResolver {
        ReadinessDayResolver()
    }

    /// Resolves what a night's recording says, before anything scores it.
    ///
    /// Built per call for the same reason as `dayResolver`.
    var nightMeasurementResolver: NightMeasurementResolver {
        NightMeasurementResolver()
    }

    /// How many nights the long-term sleep average covers.
    ///
    /// Long enough that a habit shows and a bad week does not. Unrelated to the
    /// baseline pool: that one asks what is normal for the user, this one asks
    /// whether that normal is enough.
    let longTermSleepNightCount = 60

    /// How many days of history a rebuild reaches back over.
    ///
    /// Two months is enough for the trend chart to mean something from the first
    /// launch, without turning the rebuild into a long job.
    let backfillDayCount = 60

    // MARK: - Lifecycle

    public init() {}

    // MARK: - API

    public func calculateReadinessOutcome() async throws -> ReadinessOutcome {
        let resolver = dayResolver

        guard let day = try await resolver.resolve() else {
            // The open night gates the score, not every measurement behind it.
            return .awaitingSleepData(
                expectedBy: resolver.expectedAvailability(),
                components: try await nightIndependentComponents(resolver: resolver)
            )
        }

        let result = try await calculateTrainingReadiness(for: day)

        // Four missing components alone cannot tell a refusal from an empty phone.
        if result.healthKitAccessDenied,
           await authorizationManager.needsAuthorizationRequest() {
            return .accessDenied
        }

        if result.hasInsufficientData {
            return .insufficientData
        }

        // Persisted here rather than in the feature, so the background observer
        // path records history too — it is what runs on most mornings. Only days
        // worth showing are stored; a partial read must not enter the trend.
        // A failed write must not cost the user today's score.
        do {
            try await readinessHistoryClient.save(result, day)
        } catch {
            #if DEBUG
            print("❌ Failed to persist readiness for \(day.dayStart): \(error.localizedDescription)")
            #endif
        }

        return .ready(result)
    }

    /// The components that can be measured while the night is still open.
    ///
    /// Resting heart rate reads yesterday's whole day and the load reads
    /// yesterday's active energy, so both are the same numbers the scored day
    /// will carry once the night closes. HRV and sleep are left empty: their
    /// window is the night that has not ended.
    ///
    /// - Parameter resolver: Resolver that provides the provisional day
    /// - Returns: Components with HRV and sleep empty
    /// - Throws: HealthKit errors if data access fails
    private func nightIndependentComponents(
        resolver: ReadinessDayResolver
    ) async throws -> TrainingReadinessComponents {
        guard let day = resolver.provisionalDay(now: date.now) else {
            return TrainingReadinessComponents(
                restingHeartRate: nil,
                heartRateVariability: nil,
                sleepQuality: nil,
                previousDayLoad: nil
            )
        }

        async let restingHeartRateComponent = calculateRestingHeartRateScore(for: day)
        async let activityLoadComponent = calculateActivityLoadScore(for: day)

        return try await TrainingReadinessComponents(
            restingHeartRate: restingHeartRateComponent,
            heartRateVariability: nil,
            sleepQuality: nil,
            previousDayLoad: activityLoadComponent
        )
    }

    /// Calculates readiness for an already resolved day.
    ///
    /// Separated so the day can be resolved once and reused — and so the scoring
    /// itself takes no reading of the current time.
    ///
    /// - Parameter day: The day to score
    /// - Returns: The readiness result for that day
    /// - Throws: HealthKit errors if data access fails
    /// Scores one day.
    ///
    /// - Parameters:
    ///   - day: The day to score
    ///   - includesLongTermTrends: Whether to work out the long-term sleep
    ///     average. Only the current day shows it, and nothing stores it, so a
    ///     rebuild asking for it would read sixty nights per day and throw every
    ///     answer away.
    /// - Returns: The day's score and its components
    /// - Throws: HealthKit errors if data access fails
    func calculateTrainingReadiness(
        for day: ReadinessDay,
        includesLongTermTrends: Bool = true
    ) async throws -> TrainingReadinessResult {
        // HRV and sleep compare against the same nights, and running them in
        // parallel meant each fetched that set for itself — 49 nights read twice
        // every morning, and 120 identical reads in a 60-day rebuild. Resolved
        // once, before the fan-out, at the cost of one serialised read.
        let nightWindows = try await baselineNightWindows(for: day)

        // The four components share no state and each issues its own HealthKit
        // reads, so running them in sequence only added up their latencies.
        async let restingHeartRateComponent = calculateRestingHeartRateScore(for: day)
        async let hrvComponent = calculateHRVScore(for: day, baselineWindows: nightWindows)
        async let sleepComponent = calculateSleepScore(
            for: day,
            baselineWindows: nightWindows,
            includesLongTermTrends: includesLongTermTrends
        )
        async let activityLoadComponent = calculateActivityLoadScore(for: day)

        let components = try await TrainingReadinessComponents(
            restingHeartRate: restingHeartRateComponent,
            heartRateVariability: hrvComponent,
            sleepQuality: sleepComponent,
            previousDayLoad: activityLoadComponent
        )

        let overallScore = calculateOverallScore(from: components)
        let isReliable = checkReliability(components: components)

        return TrainingReadinessResult(
            overallScore: overallScore,
            components: components,
            calculatedAt: date.now,
            isReliable: isReliable
        )
    }

    public func getTrainingReadinessHistory(days: Int) async throws -> [TrainingReadinessResult] {
        try await readinessHistoryClient.history(days)
    }

    /// Baseline windows shaped like the night the day was measured over.
    ///
    /// A sleep-anchored day reads HRV and sleep from the session itself, so its
    /// baseline has to be sessions too. Comparing roughly seven asleep hours
    /// against fourteen-hour clock windows that also cover the evening and the
    /// morning awake biased every comparison the same way — HRV is lower awake,
    /// so the difference read as a surplus that was not there, and that surplus
    /// is what pushes a day across a level boundary.
    ///
    /// A clock-anchored day has no session to measure, so both sides stay
    /// clock-shaped and the comparison is consistent again.
    ///
    /// - Parameter day: The readiness day being calculated
    /// - Returns: Baseline windows, newest first
    /// - Throws: HealthKit errors if sleep data cannot be read
    func baselineNightWindows(for day: ReadinessDay) async throws -> [ClosedRange<Date>] {
        let pool = TrainingReadinessTimeWindows.previousNights(
            count: baselinePoolDays,
            before: day,
            calendar: calendar
        )

        guard day.sleepSession != nil else { return pool }

        guard let searchStart = pool.map(\.lowerBound).min(),
              let searchEnd = pool.map(\.upperBound).max() else {
            return []
        }

        let sessions = try await sleepDataManager.nightSessions(
            in: searchStart...searchEnd,
            calendar: calendar
        )

        // Mapped over the pool rather than over the dictionary, so the result keeps
        // the pool's newest-first order that `takingFirst` depends on.
        return pool.compactMap { night in
            sessions[calendar.startOfDay(for: night.upperBound)]
                .map { $0.start...$0.end }
        }
    }

    public func rebuildHistoryIfNeeded() async throws -> Int {
        // The version flag lives outside the database, so a migration that clears
        // the table can leave the flag claiming a rebuild that no longer exists.
        // An empty history is therefore its own reason to rebuild.
        let isRebuilt = readinessHistoryClient.backfilledVersion() >= ReadinessAlgorithm.currentVersion
        let hasHistory = try await !readinessHistoryClient.history(backfillDayCount).isEmpty

        guard !isRebuilt || !hasHistory else { return 0 }

        let count = try await rebuildHistory(days: backfillDayCount)

        // Marked even when nothing was written: with no history in HealthKit there
        // is nothing to catch up on, and retrying every launch would never end.
        // Days recorded from now on arrive through the normal path anyway.
        readinessHistoryClient.setBackfilledVersion(ReadinessAlgorithm.currentVersion)

        return count
    }

    // MARK: - Private Methods

    /// Reads the whole span once, then scores every day in it from memory.
    ///
    /// - Parameter days: How many days back to rebuild
    /// - Returns: How many days had enough data to store
    private func rebuildHistory(days: Int) async throws -> Int {
        let today = calendar.startOfDay(for: date.now)
        let dayCount = max(days, 1)

        // Every scored day reaches another seven weeks back for its own baseline,
        // and the earliest night window opens the evening before that. Read live,
        // the same weeks are fetched once per day scored; read once up front, the
        // whole rebuild costs four queries and the rest is arithmetic.
        guard let prefetchStart = calendar.date(
            byAdding: .day,
            value: -(dayCount + baselinePoolDays + 2),
            to: today
        ) else {
            return 0
        }

        let prefetched = try await PrefetchedHealthSamples.covering(prefetchStart...date.now)

        // The scoring is unchanged — only where its readings come from is. Anything
        // the prefetch does not hold falls through to HealthKit on its own.
        return try await withDependencies {
            $0.personalDataManager = DefaultPersonalDataManager(sampleSource: prefetched)
            $0.sleepDataManager = DefaultSleepDataManager(sampleSource: prefetched)
        } operation: {
            try await scoreHistory(dayCount: dayCount, endingOn: today)
        }
    }

    /// Scores each day below `today` and writes the ones worth keeping.
    ///
    /// Split from `rebuildHistory(days:)` so the loop runs inside the overridden
    /// dependencies rather than resolving them before the override is in place.
    ///
    /// - Parameters:
    ///   - dayCount: How many days back to score
    ///   - today: The day the count reaches back from, exclusive
    /// - Returns: How many days had enough data to store
    private func scoreHistory(dayCount: Int, endingOn today: Date) async throws -> Int {
        let resolver = dayResolver

        var scored: [ReadinessDayResult] = []

        // Sequential on purpose: what is left to read per day is the heart rate of
        // one night, and a task group spanning two months floods the daemon with it
        // without buying time.
        for dayOffset in 1...dayCount {
            try Task.checkCancellation()

            guard let dayStart = calendar.date(byAdding: .day, value: -dayOffset, to: today),
                  let day = try await resolver.resolve(forDayStartingAt: dayStart) else {
                continue
            }

            let result = try await calculateTrainingReadiness(
                for: day,
                includesLongTermTrends: false
            )

            // Same bar as a live calculation: a partial day must not enter the
            // trend. A completely empty day is skipped like any other — it is far
            // more likely to predate the user's Watch than to mean a refusal, and
            // `healthKitAccessDenied` (four missing components) cannot tell those
            // apart. Aborting on it discarded every day already scored.
            guard !result.hasInsufficientData else { continue }

            scored.append(ReadinessDayResult(result: result, day: day))
        }

        guard !scored.isEmpty else { return 0 }

        try await readinessHistoryClient.saveMany(scored)

        return scored.count
    }

    /// Combines component scores into a 0-100 readiness score.
    ///
    /// Normalises against the components that are actually present, so a day
    /// missing HRV is not scored lower than the same day with it. A day where
    /// every component sits on its own baseline lands on the neutral score.
    private func calculateOverallScore(from components: TrainingReadinessComponents) -> Int {
        let available = components.available

        guard !available.isEmpty else { return ReadinessLevel.neutralScore }

        let points = available.reduce(0) { $0 + $1.score }

        // Positive and negative headroom differ per component, so the direction
        // of the deviation decides which pool it is measured against.
        let headroom = points >= 0
            ? available.reduce(0) { $0 + $1.maxScore }
            : available.reduce(0) { $0 + abs($1.minScore) }

        guard headroom > 0 else { return ReadinessLevel.neutralScore }

        let span = Double(ReadinessLevel.neutralScore)
        let offset = (span * Double(points) / Double(headroom)).rounded()

        return max(0, min(100, ReadinessLevel.neutralScore + Int(offset)))
    }

    private func checkReliability(components: TrainingReadinessComponents) -> Bool {
        components.available.count >= TrainingReadinessResult.minimumReliableComponents
    }
}
