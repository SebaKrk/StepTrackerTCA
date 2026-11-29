//
//  DefaultTrainingManager+iOS.swift
//  StepTrackerTCA
//
//  Created by Sebastian Sciuba on 12/06/2025.
//

#if os(iOS)
import Foundation
import HealthKit
import OSLog
import SharedModels

// MARK: - iOS-specific Setup and Configuration
extension DefaultTrainingManager {
    
    /// Sets up the handler to receive mirrored sessions from Apple Watch (iOS only)
    public func setupRemoteSessionHandler() {
        healthStore.workoutSessionMirroringStartHandler = { [weak self] mirroredSession in
            Logger.trainingManager.info("MIRRORED SESSION received — state: \(mirroredSession.state.rawValue)")
            Task {
                await WorkoutFileLogger.shared.log("[Connection] MIRRORED SESSION received (first start or reconnect) — state=\(mirroredSession.state.rawValue)")
            }
            Task { @MainActor in
                guard let self else { return }

                // Clear stale workout from previous session so SummaryFeature
                // doesn't display old data while handleWorkoutEndIOS polls HealthKit.
                self.workout = nil

                // Store mirrored session — do NOT reset other state; this session lives
                // alongside any existing state and is the Watch-primary source of truth.
                self.session = mirroredSession
                self.session?.delegate = self
                self.didLogMissingMirroredSession = false

                self.sessionState = mirroredSession.state
                self.workoutSessionIsRunning = mirroredSession.state == .running

                // Yield initial state to both streams.
                self.workoutSessionContinuation?.yield(self.workoutSessionIsRunning)
                self.workoutSessionStateContinuation?.yield(mirroredSession.state)

                // Apple Fitness-style startup flow signal — SessionFeature uses this
                // to transition from `.waitingForWatch` → `.countdown`.
                self.mirroredSessionStartedContinuation?.yield(())

                // Fresh mirrored session = link alive again (first start OR system
                // auto-reconnect after a drop) — clear any connection-lost banner.
                self.yieldWatchConnectionStatus(.connected)
            }
        }
    }

    /// Multicast stream of the mirroring-link connection status (IOS-00098-G).
    /// Every subscriber gets its own continuation; see `reference_async_stream_multicast`.
    ///
    /// Dict access is lock-guarded: the getter runs on the SUBSCRIBER's executor
    /// (TCA `.run` effect = background), while yields and terminations arrive from
    /// the main actor — without the lock this was a concurrent Dictionary mutation.
    public var watchConnectionStatusStream: AsyncStream<WatchMirroringConnectionStatus> {
        let (stream, continuation) = AsyncStream.makeStream(of: WatchMirroringConnectionStatus.self)
        let id = UUID()
        continuation.onTermination = { [weak self] _ in
            guard let self else { return }
            self.watchConnectionLock.withLock {
                _ = self.watchConnectionContinuations.removeValue(forKey: id)
            }
        }
        watchConnectionLock.withLock {
            watchConnectionContinuations[id] = continuation
        }
        return stream
    }

    /// Multicast yield — delivers the status to all active subscribers.
    /// Snapshot under lock, yield outside it (yield can synchronously resume awaiters).
    func yieldWatchConnectionStatus(_ status: WatchMirroringConnectionStatus) {
        let continuations = watchConnectionLock.withLock { Array(watchConnectionContinuations.values) }
        for continuation in continuations {
            continuation.yield(status)
        }
    }

    /// One-shot signal stream — emit happens in `setupRemoteSessionHandler` when iPhone
    /// receives the mirrored session from Watch. Convention identical to
    /// `workoutSessionStateStream`: finish previous continuation, create fresh stream.
    public var mirroredSessionStartedStream: AsyncStream<Void> {
        mirroredSessionStartedContinuation?.finish()
        // A new start: a missing session must be logged again, even right after one that never came.
        didLogMissingMirroredSession = false
        let (stream, continuation) = AsyncStream.makeStream(of: Void.self)
        mirroredSessionStartedContinuation = continuation
        return stream
    }
    
    /// Re-attaches an `HKWorkoutSession` recovered after iPhone app crash.
    ///
    /// Called from `AppDelegate.application(_:didFinishLaunchingWithOptions:)` via the
    /// always-try `recoverActiveWorkoutSession()` path. The recovered session may be
    /// `.primary` (iPhone-standalone iOS 26+ owned by `iPhoneWorkoutSession`) or
    /// `.mirroredFromRemoteDevice` (Watch-primary iPhone-side mirror managed here).
    ///
    /// `HKLiveWorkoutBuilder` and `HKLiveWorkoutDataSource` do NOT survive recovery for
    /// `.primary` sessions — they must be reattached or no further samples will be
    /// collected. For `.mirroredFromRemoteDevice` iPhone has no builder anyway (Watch
    /// owns it) — only the session reference and delegate need to be restored.
    public func recover(session: HKWorkoutSession) {
        Logger.trainingManager.info("[Recovery] re-attaching session (type=\(session.type.rawValue), state=\(session.state.rawValue))")

        self.session = session
        session.delegate = self

        if session.type == .primary {
            // Builder + dataSource rebuild is delegated to `SessionClient.recoverPrimarySession`
            // called separately from AppDelegate. Per SRP: TrainingManager handles state
            // propagation; SessionClient/WorkoutModeRouter owns iPhoneWorkoutSession lifecycle.
            Logger.trainingManager.info("[Recovery] primary session — state propagated; builder rebuild via SessionClient")
        }

        self.sessionState = session.state
        self.workoutSessionIsRunning = session.state == .running
        self.workoutSessionContinuation?.yield(self.workoutSessionIsRunning)
        self.workoutSessionStateContinuation?.yield(session.state)

        Logger.trainingManager.info("[Recovery] state propagated to subscribers")
    }

    /// Starts a workout app on the paired Apple Watch
    public func startWatchWorkout(
        workoutType: HKWorkoutActivityType,
        locationType: HKWorkoutSessionLocationType
    ) async throws {
        Logger.trainingManager.info("startWatchApp — activityType: \(workoutType.rawValue), locationType: \(locationType.rawValue)")
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = workoutType
        configuration.locationType = locationType
        try await healthStore.startWatchApp(toHandle: configuration)
        Logger.trainingManager.info("startWatchApp sent — waiting for mirrored session")
    }
}

// MARK: - iOS-specific Data Handling
extension DefaultTrainingManager {
    
    /// Process various types of data received from Apple Watch; `receivedAt` is when the system delivered it.
    internal func processReceivedWatchData(_ data: Data, receivedAt: Date = Date()) throws {
        // Try different data formats in order of likelihood

        // 1. Try WorkoutElapsedTime (for time synchronization)
        if let elapsedTime = try? JSONDecoder().decode(WorkoutElapsedTime.self, from: data) {
            Logger.trainingManager.debug("processReceivedWatchData → WorkoutElapsedTime: \(elapsedTime.timeInterval, format: .fixed(precision: 1))s")
            handleElapsedTimeUpdate(elapsedTime)
            return
        }

        // 2. Try custom WorkoutMetrics (JSON format)
        if var receivedMetrics = try? JSONDecoder().decode(WorkoutMetrics.self, from: data) {
            Logger.trainingManager.info("processReceivedWatchData → WorkoutMetrics: HR=\(receivedMetrics.heartRate, format: .fixed(precision: 0)) energy=\(receivedMetrics.activeEnergy, format: .fixed(precision: 1))")
            // An older Watch sends no number, so the iPhone numbers the reading here and every later hop shares it.
            if receivedMetrics.seq == nil, WorkoutLogStore.isVerboseEnabled {
                receivedMetrics.seq = Self.nextLocalTraceSeq()
            }
            HeartRateTrace.record(
                stage: "rx",
                bpm: receivedMetrics.heartRate,
                at: receivedAt,
                seq: receivedMetrics.seq,
                detail: receivedMetrics.sentAt.map { "watch to iPhone \(Int(receivedAt.timeIntervalSince($0) * 1000)) ms, includes the clock offset" }
            )
            handleWorkoutMetricsUpdate(receivedMetrics)
            return
        }

        // 3. Try HKStatistics array (HealthKit archived data)
        if let statisticsArray = try NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClass: HKStatistics.self, from: data) {
            Logger.trainingManager.info("processReceivedWatchData → HKStatistics[\(statisticsArray.count)]")
            handleStatisticsUpdate(statisticsArray)
            return
        }

        // 4. Try single HKStatistics object
        if let statistics = try? NSKeyedUnarchiver.unarchivedObject(ofClass: HKStatistics.self, from: data) {
            Logger.trainingManager.info("processReceivedWatchData → HKStatistics (single)")
            handleStatisticsUpdate([statistics])
            return
        }

        Logger.trainingManager.notice("processReceivedWatchData: unrecognized data format (\(data.count) bytes)")
    }
    
    /// Counts down from zero, so a negative number marks a reading this iPhone numbered itself.
    private static let localTraceSeq = OSAllocatedUnfairLock(initialState: 0)

    /// Returns the next number for a reading that came without one.
    private static func nextLocalTraceSeq() -> Int {
        localTraceSeq.withLock { count -> Int in
            count -= 1
            return count
        }
    }

    // MARK: - Private Data Processing Methods

    private func handleElapsedTimeUpdate(_ elapsedTime: WorkoutElapsedTime) {
        // Elapsed time from Watch — currently unused (iPhone uses its own ElapsedTracker).
    }

    private func handleWorkoutMetricsUpdate(_ receivedMetrics: WorkoutMetrics) {
        self.metrics = receivedMetrics
        yieldWorkoutMetrics(receivedMetrics)
    }

    private func handleStatisticsUpdate(_ statisticsArray: [HKStatistics]) {
        for statistics in statisticsArray {
            updateForStatistics(statistics)
        }
    }
}

// MARK: - iOS-specific Workout History
extension DefaultTrainingManager {
    
    /// Fetch today's workouts of a specific type
    public func fetchTodaysWorkouts(workoutType: HKWorkoutActivityType) async -> [HKWorkout] {
        let samples = try? await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[HKSample], Error>) in
            let calendar = Calendar.current
            let components = calendar.dateComponents([.year, .month, .day], from: .now)

            guard let startDate = calendar.date(from: components),
                  let endDate = calendar.date(byAdding: .day, value: 1, to: startDate) else {
                continuation.resume(returning: [])
                return
            }
            
            let todayPredicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: [])
            let workoutTypePredicate = HKQuery.predicateForWorkouts(with: workoutType)
            let compoundPredicate = NSCompoundPredicate(andPredicateWithSubpredicates: [todayPredicate, workoutTypePredicate])
            
            let sortByStartDate = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: false)
            
            let query = HKSampleQuery(sampleType: .workoutType(),
                                      predicate: compoundPredicate,
                                      limit: HKObjectQueryNoLimit,
                                      sortDescriptors: [sortByStartDate]) { (query, samples, error) in
                if let error {
                    Logger.trainingManager.error("fetchTodaysWorkouts query failed: \(error)")
                    continuation.resume(throwing: error)
                    return
                }
                continuation.resume(returning: samples ?? [])
            }
            healthStore.execute(query)
        }
        return samples as? [HKWorkout] ?? []
    }
    
    /// Fetch quantity collection for a specific workout
    public func fetchQuantityCollection(for workout: HKWorkout,
                                       quantityTypeIdentifier: HKQuantityTypeIdentifier,
                                       statisticsOptions: HKStatisticsOptions) async -> [HKStatistics] {
        let results = try? await withCheckedThrowingContinuation { (continuation: CheckedContinuation<[HKStatistics], Error>) in
            let calendar = Calendar.current
            let interval = DateComponents(minute: 1)
            let components = DateComponents(calendar: calendar, timeZone: calendar.timeZone, second: 59)

            guard let anchorDate = calendar.nextDate(after: Date(),
                                                     matching: components,
                                                     matchingPolicy: .nextTime,
                                                     repeatedTimePolicy: .first,
                                                     direction: .backward) else {
                continuation.resume(returning: [])
                return
            }

            let predicateForWorkout = HKQuery.predicateForObjects(from: workout)
            let quantityType = HKObjectType.quantityType(forIdentifier: quantityTypeIdentifier)!

            let query = HKStatisticsCollectionQuery(quantityType: quantityType,
                                                    quantitySamplePredicate: predicateForWorkout,
                                                    options: statisticsOptions,
                                                    anchorDate: anchorDate,
                                                    intervalComponents: interval)

            query.initialResultsHandler = { (query, results, error) in
                if let error = error {
                    Logger.trainingManager.error("fetchQuantityCollection query failed: \(error)")
                    continuation.resume(throwing: error)
                    return
                }

                var collection = [HKStatistics]()
                results?.enumerateStatistics(from: workout.startDate, to: workout.endDate) { (statistics, stop) in
                    collection.append(statistics)
                }
                continuation.resume(returning: collection)
            }
            healthStore.execute(query)
        }
        return results ?? []
    }
}

#endif
