//
//  ExerciseEditorFeature+State.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 21/02/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels
import SwiftUI

extension ExerciseEditorFeature {

    @ObservableState
    struct State {

        // MARK: - Mode

        /// Whether the editor is creating a new exercise or editing an existing one.
        let mode: Mode

        // MARK: - Draft

        /// The stable identifier preserved across edits — used as `ExerciseSession.id` on save.
        let originalId: UUID

        /// Snapshot of the draft at the moment the editor was opened — used to detect changes.
        let originalDraft: ExerciseSessionDraft

        /// Mutable copy of the exercise fields being edited.
        var draft: ExerciseSessionDraft

        // MARK: - Shared

        /// Accent color shared with the rest of the app.
        @Shared(.inMemory(.readinessLevelColor))
        var color: Color = .gray

        // MARK: - Alert

        @Presents var alert: AlertState<Action.Alert>?

        // MARK: - Navigation

        /// Navigation destination — exercise picker pushed on top.
        @Presents var destination: Destination.State?

        // MARK: - Computed

        /// The exercise is a bar complex: a unit of several movements.
        var isComplex: Bool {
            draft.complexParts != nil
        }

        var isSaveDisabled: Bool {
            if draft.complexParts?.isEmpty == true { return true }
            if draft.type == .unknown {
                return draft.customName?.trimmingCharacters(in: .whitespaces).isEmpty ?? true
            }
            return draft == originalDraft
        }

        var navigationTitle: String {
            mode == .create ? "New Exercise" : "Edit Exercise"
        }

        /// Whether the Target section holds anything: a value, a set scheme or a "max".
        var isTargetEnabled: Bool {
            draft.target != nil || draft.plannedSets != nil || draft.isMaxEffort
        }

        /// The type the picker shows; a "max" exercise shows the unit it counts.
        var selectedTargetType: ExerciseTargetType {
            if draft.isMaxEffort {
                return ExerciseTargetType(unit: draft.maxEffortUnit ?? draft.type.defaultMaxEffortUnit)
            }
            return draft.target?.targetType ?? .reps
        }

        /// The types the picker offers; a "max" has no value, so only units that can count one.
        var targetTypeChoices: [ExerciseTargetType] {
            draft.isMaxEffort ? [.reps, .calories, .meters, .seconds] : ExerciseTargetType.allCases
        }

        var equipmentSelectionForPicker: ExerciseEquipmentSelection {
            draft.equipmentSelection ?? .automatic
        }

        var automaticEquipment: Equipment? {
            draft.equipment ?? draft.type.defaultEquipment
        }

        /// The equipment the exercise ends up with: the user's pick, or the movement's own when left automatic.
        var resolvedEquipment: Equipment? {
            switch equipmentSelectionForPicker {
            case .automatic: automaticEquipment
            case .none: nil
            case let .equipment(equipment): equipment
            }
        }

        /// How far one stepper tap moves a weight; dumbbells come in half kilograms.
        var weightStep: Double {
            resolvedEquipment == .dumbbell ? 0.5 : 1
        }

        /// The load the Weight switch starts from for the chosen equipment.
        var defaultWeight: WeightConfiguration {
            resolvedEquipment == .dumbbell ? Self.dumbbellDefaultWeight : Self.barbellDefaultWeight
        }

        /// Typical Rx barbell load the Weight switch starts from.
        static let barbellDefaultWeight = WeightConfiguration(men: 60, women: 40)

        /// Typical Rx dumbbell load the Weight switch starts from.
        static let dumbbellDefaultWeight = WeightConfiguration(men: 22.5, women: 15)

        /// Swaps an untouched default load for the one that fits the equipment now chosen; a load the user set stays.
        mutating func refreshDefaultWeight() {
            guard draft.weight == Self.barbellDefaultWeight || draft.weight == Self.dumbbellDefaultWeight else { return }
            draft.weight = defaultWeight
        }

        // MARK: - Init

        init(exercise: ExerciseSession? = nil) {
            if let exercise {
                mode = .edit
                originalId = exercise.id
                originalDraft = ExerciseSessionDraft(exercise: exercise)
            } else {
                mode = .create
                originalId = UUID()
                originalDraft = ExerciseSessionDraft()
            }
            draft = originalDraft
        }

        // MARK: - Mode

        /// Determines whether the editor is creating a new exercise or editing an existing one.
        enum Mode {
            /// A new `ExerciseSession` is being created from scratch.
            case create
            /// An existing `ExerciseSession` is being modified.
            case edit
        }
    }
}

// MARK: - ExerciseTargetType

/// Represents the kind of target without an associated value — used as a Picker selection.
/// `.sets` is UI-only: it selects the per-set scheme (`plannedSets`) instead of
/// a single `ExerciseTarget` value.
enum ExerciseTargetType: CaseIterable {
    case reps, calories, meters, seconds, minutes, sets

    var displayName: String {
        switch self {
        case .reps:     return "Reps"
        case .calories: return "Calories"
        case .meters:   return "Meters"
        case .seconds:  return "Seconds"
        case .minutes:  return "Minutes"
        case .sets:     return "Sets"
        }
    }

    /// The type that shows the unit a "max" exercise counts.
    init(unit: SetUnit) {
        switch unit {
        case .reps:     self = .reps
        case .calories: self = .calories
        case .meters:   self = .meters
        case .seconds:  self = .seconds
        }
    }

    /// The unit a "max" exercise counts; `nil` for the types a "max" cannot use.
    var maxEffortUnit: SetUnit? {
        switch self {
        case .reps:     return .reps
        case .calories: return .calories
        case .meters:   return .meters
        case .seconds:  return .seconds
        case .minutes, .sets: return nil
        }
    }

    /// Builds an `ExerciseTarget` preserving the given value.
    func makeTarget(value: Int) -> ExerciseTarget {
        switch self {
        case .reps:     return .reps(value)
        case .calories: return .calories(value)
        case .meters:   return .meters(value)
        case .seconds:  return .seconds(value)
        case .minutes:  return .minutes(value)
        // Never reached — the reducer routes `.sets` to `plannedSets` before
        // building a target; kept only for switch exhaustiveness.
        case .sets:     return .reps(value)
        }
    }
}

extension ExerciseTarget {

    /// Maps the target to its type (without associated value).
    var targetType: ExerciseTargetType {
        switch self {
        case .reps:     return .reps
        case .calories: return .calories
        case .meters:   return .meters
        case .seconds:  return .seconds
        case .minutes:  return .minutes
        case .rounds:   return .reps
        case .laps:     return .meters
        }
    }

    /// The raw integer value of the target.
    var value: Int {
        switch self {
        case .reps(let v),
             .calories(let v),
             .meters(let v),
             .seconds(let v),
             .minutes(let v),
             .rounds(let v),
             .laps(let v):
            return v
        }
    }
}
