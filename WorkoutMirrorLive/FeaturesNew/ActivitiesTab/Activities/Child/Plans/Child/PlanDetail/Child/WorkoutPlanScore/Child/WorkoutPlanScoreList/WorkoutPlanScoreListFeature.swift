//
//  WorkoutPlanScoreListFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 08/03/2026.
//

import ComposableArchitecture
import HealthHub
import HealthKit
import IssueReporting
import SharedModels

@Reducer
struct WorkoutPlanScoreListFeature {

    // MARK: - Dependency

    @Dependency(\.activityClient) var activityClient
    @Dependency(\.effortScoreClient) var effortScoreClient
    @Dependency(\.maxHeartRateClient) var maxHeartRateClient

    // MARK: - State

    @ObservableState
    struct State {

        /// The training session whose history is displayed.
        var trainingSession: TrainingSession

        /// Child feature managing fetch and load state for workout scores.
        var scoreLoader: WorkoutPlanScoreFeature.State

        /// The score whose linked workout is being fetched; `nil` when idle.
        var openingScoreID: WorkoutPlanScore.ID?

        /// Change against the previous execution, keyed by result.
        var changesByResultID: [WorkoutSessionResult.ID: WodScoreChange] = [:]

        /// Effort points of each execution that has them.
        var effortPointsByScoreID: [WorkoutPlanScore.ID: Int] = [:]

        /// Effort points compared with the previous execution that has them.
        var effortDeltaByScoreID: [WorkoutPlanScore.ID: Int] = [:]

        @Presents var destination: Destination.State?

        init(trainingSession: TrainingSession) {
            self.trainingSession = trainingSession
            self.scoreLoader = WorkoutPlanScoreFeature.State(trainingSessionId: trainingSession.id)
        }
    }

    // MARK: - Action

    @CasePathable
    enum Action: ViewAction {

        /// Forwarded actions from the score loader child feature.
        case scoreLoader(WorkoutPlanScoreFeature.Action)

        case view(View)
        case destination(PresentationAction<Destination.Action>)

        /// The linked workout and its max heart rate arrived.
        case activityLoaded(HKWorkout, Double)

        /// The linked workout is gone from HealthKit, so the stored results open instead.
        case activityMissing(WorkoutPlanScore)

        /// Effort points of the listed executions arrived from the local store.
        case effortPointsLoaded([WorkoutPlanScore.ID: Int])

        @CasePathable
        enum View {

            /// Triggered when the view appears — starts loading history.
            case viewDidAppear

            /// User tapped a score row — opens the activity behind it.
            case scoreTapped(WorkoutPlanScore)

            /// User tapped retry after a load failure.
            case retryTapped

            /// User tapped "Porównaj" with the selected scores.
            case compareTapped([WorkoutPlanScore])
        }
    }

    // MARK: - Destination

    @Reducer
    enum Destination {

        /// Show the full activity behind a single workout score.
        case activityDetails(ActivityDetailsFeature)

        /// Show the stored results of a score whose workout left HealthKit.
        case detail(WorkoutPlanScoreDetailFeature)

        /// Compare two or more selected workout scores.
        case comparison(WorkoutPlanScoreComparisonFeature)
    }

    // MARK: - Body

    var body: some Reducer<State, Action> {
        Scope(state: \.scoreLoader, action: \.scoreLoader) {
            WorkoutPlanScoreFeature()
        }
        Reduce { state, action in
            switch action {

                // MARK: - View Action

            case .view(.viewDidAppear):
                return .send(.scoreLoader(.load))

            case .view(.retryTapped):
                return .send(.scoreLoader(.load))

            case let .view(.scoreTapped(score)):
                guard state.openingScoreID == nil, state.destination == nil else { return .none }
                state.openingScoreID = score.id
                return .run { [activityClient, maxHeartRateClient] send in
                    guard let workout = try await activityClient.fetchWorkoutById(score.hkWorkoutId) else {
                        await send(.activityMissing(score))
                        return
                    }
                    let maxHR = await maxHeartRateClient.forWorkout(workout)
                    await send(.activityLoaded(workout, maxHR))
                } catch: { error, send in
                    reportIssue(error)
                    await send(.activityMissing(score))
                }

            case let .activityLoaded(workout, maxHR):
                state.openingScoreID = nil
                state.destination = .activityDetails(
                    ActivityDetailsFeature.State(workout: workout, maxHeartRate: maxHR)
                )
                return .none

            case let .activityMissing(score):
                state.openingScoreID = nil
                state.destination = .detail(WorkoutPlanScoreDetailFeature.State(score: score))
                return .none

            case let .view(.compareTapped(scores)):
                state.destination = .comparison(WorkoutPlanScoreComparisonFeature.State(scores: scores))
                return .none

                // MARK: - Destination

            case .destination:
                return .none

                // MARK: - Score Loader

            case let .scoreLoader(.loaded(scores)):
                state.changesByResultID = Self.changes(in: scores)
                state.effortDeltaByScoreID = Self.effortDeltas(points: state.effortPointsByScoreID, scores: scores)
                return .run { [effortScoreClient] send in
                    var points: [WorkoutPlanScore.ID: Int] = [:]
                    for score in scores {
                        points[score.id] = try? await effortScoreClient.fetchByHKWorkoutId(score.hkWorkoutId)?.points
                    }
                    await send(.effortPointsLoaded(points))
                }
                .cancellable(id: WorkoutPlanScoreListCancelID.effortPoints, cancelInFlight: true)

            case let .effortPointsLoaded(points):
                state.effortPointsByScoreID = points
                state.effortDeltaByScoreID = Self.effortDeltas(points: points, scores: state.scoreLoader.scores)
                return .none

            case .scoreLoader:
                return .none
            }
        }
        .ifLet(\.$destination, action: \.destination)
    }

    // MARK: - Comparison

    /// Pairs every result with the same-named result of the nearest older execution; `scores` are newest first.
    private static func changes(in scores: [WorkoutPlanScore]) -> [WorkoutSessionResult.ID: WodScoreChange] {
        var changes: [WorkoutSessionResult.ID: WodScoreChange] = [:]
        for (index, score) in scores.enumerated() {
            let olderScores = scores[(index + 1)...]
            for result in score.results {
                let previous = olderScores.lazy
                    .compactMap { older in older.results.first { $0.name == result.name } }
                    .first
                guard let previous else { continue }
                changes[result.id] = WodScoreChange(from: previous.scoreResult, to: result.scoreResult)
            }
        }
        return changes
    }

    /// Effort points minus those of the nearest older execution that has any; `scores` are newest first.
    private static func effortDeltas(
        points: [WorkoutPlanScore.ID: Int],
        scores: [WorkoutPlanScore]
    ) -> [WorkoutPlanScore.ID: Int] {
        var deltas: [WorkoutPlanScore.ID: Int] = [:]
        for (index, score) in scores.enumerated() {
            guard let current = points[score.id] else { continue }
            let previous = scores[(index + 1)...].lazy.compactMap { points[$0.id] }.first
            guard let previous, previous != current else { continue }
            deltas[score.id] = current - previous
        }
        return deltas
    }
}
