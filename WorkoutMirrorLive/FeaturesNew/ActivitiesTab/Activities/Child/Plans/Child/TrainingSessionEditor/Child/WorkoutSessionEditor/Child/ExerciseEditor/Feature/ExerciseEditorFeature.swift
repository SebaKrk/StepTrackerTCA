//
//  ExerciseEditorFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 21/02/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels

@Reducer
struct ExerciseEditorFeature {

    // MARK: - Dependencies

    @Dependency(\.dismiss) var dismiss

    // MARK: - Body

    var body: some Reducer<State, Action> {
        BindingReducer()
        Reduce { state, action in
            switch action {

            case .binding:
                return .none

            case .view(.saveTapped):
                // Sets are edited structurally in the Sets section — Notes is a
                // plain note and never re-parsed into plannedSets.
                let exercise = ExerciseSession(id: state.originalId, draft: state.draft)
                return .run { send in
                    await send(.delegate(.saved(exercise)))
                    await dismiss()
                }

            case .view(.deleteTapped):
                state.alert = .confirmDelete(name: state.draft.type.displayName)
                return .none

            case .alert(.presented(.deleteConfirmed)):
                let id = state.originalId
                return .run { send in
                    await send(.delegate(.deleted(id)))
                    await dismiss()
                }

            case .alert:
                return .none

            case .view(.pickExerciseTapped):
                state.destination = .picker(ExercisePickerFeature.State())
                return .none

            case .view(.complexToggled(let enabled)):
                if enabled {
                    state.draft.type = .unknown
                    state.draft.customName = String(localized: "Bar complex")
                    state.draft.equipment = nil
                    state.draft.equipmentSelection = nil
                    state.draft.complexParts = []
                } else {
                    state.draft.type = ExerciseSessionDraft().type
                    state.draft.customName = nil
                    state.draft.complexParts = nil
                }
                return .none

            case .view(.addComplexPartTapped):
                state.destination = .partPicker(ExercisePickerFeature.State())
                return .none

            case .view(.removeComplexPart(let index)):
                guard var parts = state.draft.complexParts, parts.indices.contains(index) else { return .none }
                parts.remove(at: index)
                state.draft.complexParts = parts
                return .none

            case .view(.equipmentSelectionChanged(let selection)):
                state.draft.equipmentSelection = selection
                state.refreshDefaultWeight()
                return .none

            case .view(.targetToggled(let enabled)):
                state.draft.target = enabled ? .reps(10) : nil
                state.draft.plannedSets = nil
                state.draft.isMaxEffort = false
                state.draft.maxEffortUnit = nil
                return .none

            case .view(.maxEffortToggled(let enabled)):
                if enabled {
                    // Only a unit the user picked is kept; otherwise it follows the movement.
                    state.draft.maxEffortUnit = state.draft.target?.targetType.maxEffortUnit
                        ?? state.draft.maxEffortUnit
                    state.draft.isMaxEffort = true
                    state.draft.target = nil
                    state.draft.plannedSets = nil
                } else {
                    let unit = state.draft.maxEffortUnit ?? state.draft.type.defaultMaxEffortUnit
                    state.draft.isMaxEffort = false
                    state.draft.maxEffortUnit = nil
                    state.draft.target = ExerciseTargetType(unit: unit).makeTarget(value: 10)
                }
                return .none

            case .view(.targetTypeChanged(let type)):
                // A "max" keeps no value, so the type only picks the unit it counts.
                if state.draft.isMaxEffort {
                    if let unit = type.maxEffortUnit { state.draft.maxEffortUnit = unit }
                    return .none
                }
                // The value survives mode switches: reps ⇄ sets carry it over.
                let currentValue = state.draft.target?.value
                    ?? state.draft.plannedSets?.first?.reps
                    ?? 10
                if type == .sets {
                    state.draft.target = nil
                    if state.draft.plannedSets == nil {
                        state.draft.plannedSets = Array(
                            repeating: PlannedSet(reps: currentValue), count: 3
                        )
                    }
                } else {
                    state.draft.plannedSets = nil
                    state.draft.target = type.makeTarget(value: currentValue)
                }
                return .none

            case .view(.targetValueChanged(let value)):
                let type = state.draft.target?.targetType ?? .reps
                state.draft.target = type.makeTarget(value: max(1, value))
                return .none

            case .view(.setsCountChanged(let count)):
                guard var sets = state.draft.plannedSets, count >= 1 else { return .none }
                while sets.count < count { sets.append(sets.last ?? PlannedSet(reps: 10)) }
                while sets.count > count { sets.removeLast() }
                state.draft.plannedSets = sets
                return .none

            case .view(.setRepsChanged(let index, let reps)):
                guard var sets = state.draft.plannedSets, sets.indices.contains(index) else { return .none }
                // Reps-only edit — the scanned weight, unit and percent survive.
                sets[index] = sets[index].withReps(max(1, reps))
                state.draft.plannedSets = sets
                return .none

            // MARK: - Destination

            case .destination(.presented(.picker(.delegate(.selected(let type))))):
                state.draft.type = type
                if !type.supportsEquipmentSelection {
                    state.draft.equipment = nil
                    state.draft.equipmentSelection = nil
                }
                if type != .unknown { state.draft.customName = nil }
                state.refreshDefaultWeight()
                return .none

            case .destination(.presented(.partPicker(.delegate(.selected(let type))))):
                state.draft.complexParts = (state.draft.complexParts ?? []) + [type]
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
