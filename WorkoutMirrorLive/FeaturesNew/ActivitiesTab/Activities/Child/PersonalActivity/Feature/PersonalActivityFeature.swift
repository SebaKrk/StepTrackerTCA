//
//  PersonalActivityFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 01/02/2026.
//

import ComposableArchitecture
import Foundation
import HealthHub
import HealthKit
import IssueReporting
import SharedModels

@Reducer
struct PersonalActivityFeature {

    // MARK: - Dependency

    @Dependency(\.activityClient) var activityClient
    @Dependency(\.maxHeartRateClient) var maxHeartRateClient
    @Dependency(\.effortScoreClient) var effortScoreClient
    @Dependency(\.workoutPlanScoreClient) var workoutPlanScoreClient

    // MARK: - Reducer
    
    var body: some Reducer<State, Action> {
        Reduce<State, Action> { state, action in
            switch action {
                
                // MARK: - Action
                
            case let .changePhase(value):
                state.phase = value
                return .none
                
            case .fetchWorkouts:
                if state.phase != .loaded {
                    state.phase = .loading
                }
                let days = state.days
                let descriptors = state.sortDescriptors
                return .run { send in
                    await send(.workoutsFetched(
                        Result {
                            try await activityClient.fetchWorkouts(days, descriptors)
                        }
                    ))
                }
                // cancelInFlight: a new fetch (observer burst, filter change) kills the ENTIRE
                // previous pipeline (fetch → maxHR → zones) — without this, parallel
                // runs flickered badges and could complete in the wrong order
                // (review cluster E).
                .cancellable(id: PersonalActivityCancelID.fetchPipeline, cancelInFlight: true)

            case let .workoutsFetched(.success(workouts)):
                state.workouts = workouts
                state.openWorkoutIDs = SubscriptionTier.basic.openIDs(
                    mostRecentOf: workouts.map { (id: $0.uuid, date: $0.startDate) }
                )
                // Zone badges stay until the new analysis replaces them; clearing them here blinked every row.
                refreshActivityTypes(&state)
                applyFilters(&state)

                guard !workouts.isEmpty else {
                    state.maxHRByWorkout = [:]
                    return .send(.allWorkoutZonesAnalyzed([:]))
                }

                return .run { [maxHeartRateClient] send in
                    var maxHRMap: [UUID: Double] = [:]
                    await withTaskGroup(of: (UUID, Double).self) { group in
                        for workout in workouts {
                            group.addTask {
                                let maxHR = await maxHeartRateClient.forWorkout(workout)
                                return (workout.uuid, maxHR)
                            }
                        }
                        for await (workoutID, maxHR) in group {
                            maxHRMap[workoutID] = maxHR
                        }
                    }
                    await send(.maxHRByWorkoutResolved(maxHRMap))
                }
                // Pipeline stage — same ID as the fetch (without cancelInFlight): a new fetch
                // also kills this stage if it is in flight.
                .cancellable(id: PersonalActivityCancelID.fetchPipeline)
                .merge(with: loadExerciseNames(for: workouts.map(\.uuid)))

            case let .exerciseNamesLoaded(namesByWorkout):
                state.exerciseNamesByWorkout = namesByWorkout
                applyFilters(&state)
                return .none

            case let .maxHRByWorkoutResolved(map):
                state.maxHRByWorkout = map
                let workouts = state.workouts

                guard !workouts.isEmpty else {
                    return .send(.allWorkoutZonesAnalyzed([:]))
                }

                return .run { [activityClient] send in
                    var zoneResults: [UUID: PrimaryZoneInfo] = [:]
                    await withTaskGroup(of: (UUID, PrimaryZoneInfo?).self) { group in
                        for workout in workouts {
                            let maxHR = map[workout.uuid] ?? 190
                            group.addTask {
                                let zoneInfo = try? await activityClient.analyzeWorkoutZones(workout, maxHR)
                                return (workout.uuid, zoneInfo)
                            }
                        }
                        for await (workoutID, zoneInfo) in group {
                            if let zoneInfo {
                                zoneResults[workoutID] = zoneInfo
                            }
                        }
                    }
                    await send(.allWorkoutZonesAnalyzed(zoneResults))
                }
                .cancellable(id: PersonalActivityCancelID.fetchPipeline)
                
            case let .workoutsFetched(.failure(error)):
                dump(error)
                // A failed refresh keeps the workouts already on screen.
                guard state.phase != .loaded else { return .none }
                return .send(.changePhase(.failed))
                
            case let .allWorkoutZonesAnalyzed(zoneInfo):
                state.zoneInfo = zoneInfo
                state.phase = .loaded
                return .none

            case .scrollToTop:
                state.scrollToTopToken += 1
                return .none

                // MARK: - View Action

            case let .view(.scrolledChanged(isScrolled)):
                guard state.isScrolled != isScrolled else { return .none }
                state.isScrolled = isScrolled
                return .none
                
            case .view(.viewDidAppear):
                return .merge(
                    .send(.fetchWorkouts),
                    // Push-based refresh (R5): HealthKit itself signals a change in the workout
                    // collection (e.g. Watch→iPhone sync arrived after a finished workout) —
                    // the list refreshes without polling and without user action.
                    .run { [activityClient] send in
                        for await _ in activityClient.observeWorkoutChanges() {
                            await send(.workoutStoreChanged)
                        }
                    }
                    .cancellable(id: PersonalActivityCancelID.workoutChangesObserver, cancelInFlight: true)
                )

            case .workoutStoreChanged:
                // Debounce (review cluster E): an emission burst (multi-workout sync) restarts
                // the 500 ms counter — the pipeline starts ONCE, after the changes settle.
                return .run { send in
                    try? await Task.sleep(for: .milliseconds(500))
                    await send(.fetchWorkouts)
                }
                .cancellable(id: PersonalActivityCancelID.observerDebounce, cancelInFlight: true)
                
            case let .view(.changeDays(value)):
                state.days = value
                state.phase = .loading
                return .send(.fetchWorkouts)
                
            case let .view(.changeSortOption(value)):
                state.sortDescriptors = value
                state.phase = .loading
                return .send(.fetchWorkouts)

            case let .view(.changeActivityTypeFilter(type)):
                state.activityTypeFilter = type
                applyFilters(&state)
                return .none

            case let .view(.changeExerciseSearchText(text)):
                state.exerciseSearchText = text
                applyFilters(&state)
                return .none

            case let .view(.changeSearching(isSearching)):
                state.isSearching = isSearching
                guard !isSearching else { return .none }
                state.exerciseSearchText = ""
                applyFilters(&state)
                return .none

            case let .view(.openDetails(workout)):
                guard !state.isLocked(workout) else {
                    state.destination = .subscriptionOffer(SubscriptionOfferFeature.State())
                    return .none
                }
                state.destination = .activityDetails(
                    ActivityDetailsFeature.State(
                        workout: workout,
                        maxHeartRate: state.maxHRByWorkout[workout.uuid] ?? 190,
                        primaryZoneInfo: state.zoneInfo[workout.uuid]
                    )
                )
                return .none
                
            case .view(.unlockOlderTapped):
                state.destination = .subscriptionOffer(SubscriptionOfferFeature.State())
                return .none

            case let .view(.showZoneInfo(zone)):
                state.destination = .zoneInfo(
                    HeartRateZoneInfoFeature.State(
                        selectedZone: zone,
                        descriptionIsExpanded: true,
                        displayMode: .singleZone(zone)
                    )
                )
                return .none

            case .view(.refresh):
                return .send(.fetchWorkouts)

            case let .view(.deleteWorkoutSwiped(workout)):
                state.workoutToDelete = workout
                state.deleteAlert = .deleteWorkout
                return .none

            case .alert(.presented(.confirmDelete)):
                let workout = state.workoutToDelete
                state.workoutToDelete = nil
                return .run { [activityClient, effortScoreClient] send in
                    if let workout {
                        do {
                            try await activityClient.deleteWorkout(workout)
                            // Clean up the effort-score record so its points don't
                            // linger in monthly aggregates for a deleted workout.
                            try? await effortScoreClient.deleteByHKWorkoutId(workout.uuid)
                            await send(.fetchWorkouts)
                        } catch {
                            await send(.deleteFailed)
                        }
                    }
                }

            case .alert(.dismiss):
                state.workoutToDelete = nil
                return .none

            case .deleteFailed:
                state.errorAlert = .cannotDelete
                return .none

            case .errorAlert:
                return .none

                // MARK: - Destination

            case .destination(.dismiss):
                // Results may have been edited in details — names come from a one-shot read.
                return loadExerciseNames(for: state.workouts.map(\.uuid))

            case .destination:
                // The "Uzupełnij wyniki" badge updates itself — `pendingScores` is an
                // observed SQLiteData query, saving results in details/Summary
                // lands here without a manual refetch.
                return .none
            }
        }
        .ifLet(\.$deleteAlert, action: \.alert)
        .ifLet(\.$errorAlert, action: \.errorAlert)
        .ifLet(\.$destination, action: \.destination)
    }

    // MARK: - Effects

    private func loadExerciseNames(for workoutIds: [UUID]) -> Effect<Action> {
        .run { [workoutPlanScoreClient] send in
            await withErrorReporting {
                try await send(.exerciseNamesLoaded(workoutPlanScoreClient.fetchExerciseNames(workoutIds)))
            }
        }
        .cancellable(id: PersonalActivityCancelID.exerciseNames, cancelInFlight: true)
    }

    // MARK: - Filters

    // Unknown HealthKit types all display as "Other" — keyed by name so the menu lists it once.
    private func refreshActivityTypes(_ state: inout State) {
        var seenNames = Set<String>()
        let types = state.workouts
            .map(\.workoutActivityType)
            .filter { seenNames.insert($0.name).inserted }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        state.availableActivityTypes = types
        state.activityTypeCounts = Dictionary(
            state.workouts.map { ($0.workoutActivityType.name, 1) },
            uniquingKeysWith: +
        )
        if let selected = state.activityTypeFilter, !seenNames.contains(selected.name) {
            state.activityTypeFilter = nil
        }
    }

    private func applyFilters(_ state: inout State) {
        let query = state.exerciseSearchText.trimmingCharacters(in: .whitespaces)
        let typeName = state.activityTypeFilter?.name
        let namesByWorkout = state.exerciseNamesByWorkout
        state.filteredWorkouts = state.workouts.filter { workout in
            let typeMatches = typeName == nil || workout.workoutActivityType.name == typeName
            let exerciseMatches = query.isEmpty
                || namesByWorkout[workout.uuid]?.localizedStandardContains(query) == true
            return typeMatches && exerciseMatches
        }
    }
}

// MARK: - Cancel IDs

/// Cancel identifiers used by `PersonalActivityFeature` long-running effects.
///
/// `nonisolated` — see `SessionWatchCancelID` for rationale (project-wide
/// `defaultIsolation(MainActor.self)` vs `cancellable(id:)` Sendable requirement).
nonisolated enum PersonalActivityCancelID: Hashable, Sendable {

    /// HealthKit workout-collection observer (R5 push refresh). Lives as long as the
    /// list feature; started on `viewDidAppear`, `cancelInFlight` guards re-appear
    /// duplicates.
    case workoutChangesObserver

    /// 500 ms debounce between an observer emission and the actual fetch —
    /// collapses multi-workout sync bursts into a single pipeline run.
    case observerDebounce

    /// The whole fetch pipeline (fetch → per-workout maxHR → zone analysis).
    /// A new `fetchWorkouts` cancels any in-flight stage (`cancelInFlight` on the
    /// first stage), preventing interleaved snapshots and badge flicker.
    case fetchPipeline

    /// Exercise-name read for plan-linked workouts — a newer read replaces an in-flight one.
    case exerciseNames
}

