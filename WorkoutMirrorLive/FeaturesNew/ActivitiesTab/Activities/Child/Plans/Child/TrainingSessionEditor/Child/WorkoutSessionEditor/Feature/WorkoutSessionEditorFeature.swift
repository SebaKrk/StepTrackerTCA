//
//  WorkoutSessionEditorFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 21/02/2026.
//

import ComposableArchitecture
import SharedModels
import SwiftUI

@Reducer
struct WorkoutSessionEditorFeature {

    // MARK: - Dependencies

    @Dependency(\.dismiss) var dismiss

    // MARK: - Body

    var body: some Reducer<State, Action> {
        BindingReducer()
        Reduce { state, action in
            switch action {

            case .binding(\.draft.type):
                // Switching to Rounds seeds a sensible default; leaving it clears
                // the interval so a stale config never rides along another type.
                if state.draft.type == .intervals {
                    if state.draft.interval == nil {
                        state.draft.interval = IntervalPlan(workSeconds: 30, restSeconds: 30, rounds: 12)
                    }
                    state.draft.timeCap = nil
                    state.draft.rounds = nil
                } else {
                    state.draft.interval = nil
                }
                // A rep ladder only means something for time; no other type can express
                // it and the editor offers no way to clear it by hand.
                if state.draft.type != .forTime {
                    state.draft.repScheme = nil
                    state.draft.fitnessRun = nil
                }
                return .none

            case .binding:
                return .none

            case .view(.saveTapped):
                let workout = WorkoutSessionNew(id: state.originalId, draft: state.draft)
                return .run { send in
                    await send(.delegate(.saved(workout)))
                    await dismiss()
                }

            case .view(.deleteTapped):
                state.alert = .confirmDelete(name: state.draft.name)
                return .none

            case .alert(.presented(.deleteConfirmed)):
                let id = state.originalId
                return .run { send in
                    await send(.delegate(.deleted(id)))
                    await dismiss()
                }

            case .alert:
                return .none

            // MARK: - Exercises

            case .view(.exerciseAddTapped):
                state.destination = .exerciseEditor(ExerciseEditorFeature.State())
                return .none

            case .view(.exerciseTapped(let exercise)):
                state.destination = .exerciseEditor(ExerciseEditorFeature.State(exercise: exercise))
                return .none

            case .view(.exerciseMoved(let from, let to)):
                state.draft.exercises.move(fromOffsets: from, toOffset: to)
                return .none

            case .view(.exerciseDeleted(let offsets)):
                state.draft.exercises.remove(atOffsets: offsets)
                return .none

            case .view(.exerciseDuplicated(let index)):
                guard state.draft.exercises.indices.contains(index) else { return .none }
                let copy = ExerciseSession(draft: ExerciseSessionDraft(exercise: state.draft.exercises[index]))
                state.draft.exercises.insert(copy, at: index + 1)
                return .none

            case .destination(.presented(.exerciseEditor(.delegate(.saved(let exercise))))):
                if let index = state.draft.exercises.firstIndex(where: { $0.id == exercise.id }) {
                    state.draft.exercises[index] = exercise
                } else {
                    state.draft.exercises.append(exercise)
                }
                return .none

            case .destination(.presented(.exerciseEditor(.delegate(.deleted(let id))))):
                state.draft.exercises.removeAll { $0.id == id }
                return .none

            case .destination:
                return .none

            case .delegate:
                return .none
            }
        }
        .ifLet(\.$alert, action: \.alert)
        .ifLet(\.$destination, action: \.destination)
    }
}
