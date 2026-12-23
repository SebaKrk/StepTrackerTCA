//
//  ActivityPlanScoreFeature.swift
//  WorkoutMirrorLive
//

import ComposableArchitecture
import Foundation
import SharedModels
import SwiftUI

/// Minimal child feature that loads a single `WorkoutPlanScore` for a specific HKWorkout.
///
/// Used in `ActivityDetailsFeature` to display WOD results when a workout was executed
/// according to a training plan.
@Reducer
struct ActivityPlanScoreFeature {

    // MARK: - Dependency

    @Dependency(\.workoutPlanScoreClient) var client
    @Dependency(\.exerciseLogClient) var exerciseLogClient
    @Dependency(\.date.now) var now

    // MARK: - Cancellation

    /// `nonisolated` so `cancellable(id:)` accepts it under the target's main-actor default.
    nonisolated enum CancelID: Hashable, Sendable {

        /// The score fetch and the exercise-log fetch that follows it.
        case load
    }

    // MARK: - State

    @ObservableState
    struct State {

        /// The HKWorkout UUID used to look up the associated training plan score.
        var hkWorkoutId: UUID

        /// Current loading state of the WOD results.
        var loadState: LoadState = .loading

        /// All `ExerciseLog`s linked to the loaded `WorkoutPlanScore`.
        /// Used to (a) decide whether each WOD is still editable, (b) populate the
        /// edit sheet with current values.
        var exerciseLogs: [ExerciseLog] = []

        /// Read-only result cards (shared WorkoutResultsFeature — same cards as Summary).
        var resultCards: WorkoutResultsFeature.State = .init()

        /// Unlink confirmation, or the error shown when unlinking failed.
        @Presents var alert: AlertState<Action.Alert>?
    }

    // MARK: - Action

    @CasePathable
    enum Action {

        /// Triggers a fetch of the WOD score for `hkWorkoutId`.
        case fetchScore

        /// Fetch completed. `nil` means no plan was associated with this workout.
        case scoreFetched(WorkoutPlanScore?)

        /// Fetch failed — `reportIssue` was called with the underlying error.
        case scoreFetchFailed

        /// ExerciseLogs for this workout were loaded.
        case exerciseLogsLoaded([ExerciseLog])

        /// User tapped "Edytuj" on the WOD at the given index in `score.results`.
        case editTapped(wodIndex: Int)

        /// User tapped the pending-results container — asks the parent to open the
        /// fill-in flow (the parent owns the manual-entry navigation).
        case fillResultsTapped

        /// User asked to unlink the plan from this workout.
        case unlinkTapped

        /// The plan link, its results and exercise logs were removed.
        case unlinked

        /// Unlinking failed — `reportIssue` was called with the underlying error.
        case unlinkFailed

        /// Buttons of the unlink alerts.
        case alert(PresentationAction<Alert>)

        /// Forwarded actions of the read-only result cards.
        case resultCards(WorkoutResultsFeature.Action)

        /// Actions the parent (`ActivityDetailsFeature`) observes.
        case delegate(Delegate)

        @CasePathable
        enum Alert {

            /// User confirmed unlinking the plan.
            case confirmUnlink
        }

        @CasePathable
        enum Delegate {

            /// User wants to fill in the (still empty) results of the linked plan.
            case fillResultsTapped
        }
    }

    // MARK: - Reducer

    var body: some Reducer<State, Action> {
        Scope(state: \.resultCards, action: \.resultCards) {
            WorkoutResultsFeature()
        }
        Reduce { state, action in
            switch action {

            case .fetchScore:
                // A refetch keeps the results already on screen.
                if !state.loadState.is(\.loaded) {
                    state.loadState = .loading
                }
                return .run { [id = state.hkWorkoutId] send in
                    do {
                        let score = try await client.fetchByHKWorkoutId(id)
                        await send(.scoreFetched(score))
                    } catch is CancellationError {
                        // Replaced by a newer fetch or by unlinking; nothing to report.
                    } catch {
                        reportIssue(error)
                        await send(.scoreFetchFailed)
                    }
                }
                .cancellable(id: CancelID.load, cancelInFlight: true)

            case let .scoreFetched(score):
                state.loadState = score.map { .loaded($0) } ?? .notFound
                state.resultCards = score.map { .readOnly(results: $0.results) } ?? .init()
                guard let score else { return .none }
                return .run { [exerciseLogClient] send in
                    do {
                        let logs = try await exerciseLogClient.fetchByWorkoutPlanScoreId(score.id)
                        await send(.exerciseLogsLoaded(logs))
                    } catch is CancellationError {
                        // Replaced by a newer fetch or by unlinking; nothing to report.
                    } catch {
                        reportIssue(error)
                    }
                }
                .cancellable(id: CancelID.load)

            case .scoreFetchFailed:
                // A failed refetch keeps the results already on screen.
                if !state.loadState.is(\.loaded) {
                    state.loadState = .failed
                }
                return .none

            case let .exerciseLogsLoaded(logs):
                state.exerciseLogs = logs
                return .none

            case .fillResultsTapped:
                return .send(.delegate(.fillResultsTapped))

            case .delegate:
                return .none

            case .editTapped:
                // Per-WOD sheets are gone — editing goes through the Summary
                // manual-entry flow, same as the fill-in path.
                return .send(.delegate(.fillResultsTapped))

            case .unlinkTapped:
                state.alert = .confirmUnlink
                return .none

            case .alert(.presented(.confirmUnlink)):
                // A fetch still in flight must not bring the removed plan back.
                return .merge(
                    .cancel(id: CancelID.load),
                    .run { [client, id = state.hkWorkoutId] send in
                        try await client.unlink(id)
                        await send(.unlinked, animation: .default)
                    } catch: { error, send in
                        reportIssue(error)
                        await send(.unlinkFailed)
                    }
                )

            case .alert:
                return .none

            case .unlinked:
                state.exerciseLogs = []
                state.resultCards = .init()
                state.loadState = .notFound
                return .none

            case .unlinkFailed:
                state.alert = .unlinkFailed
                return .none

            case .resultCards:
                return .none
            }
        }
        .ifLet(\.$alert, action: \.alert)
    }

}

// MARK: - LoadState

extension ActivityPlanScoreFeature {

    /// Represents the possible states of the WOD results fetch.
    @CasePathable
    enum LoadState: Equatable {

        /// Fetch is in progress.
        case loading

        /// Score found — workout was executed according to a training plan.
        case loaded(WorkoutPlanScore)

        /// No score found — workout had no associated plan. Nothing is displayed.
        case notFound

        /// Fetch failed — error was reported via `reportIssue`. Nothing is displayed.
        case failed

    }

}
