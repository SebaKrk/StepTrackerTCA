//
//  TrainingSession+CatalogRematch.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 12/07/2026.
//

import Foundation

// MARK: - Catalog Re-match

/// One-time repair pass support: plans store the `ExerciseType` resolved at
/// scan time, so extending the catalog (new cases/aliases) does not fix
/// already-saved data by itself. These helpers rebuild the affected value tree
/// with `.unknown` entries re-resolved, preserving every identity (`id`) so
/// downstream references stay valid. All return `nil` when nothing changed,
/// letting callers skip database writes for untouched records.

extension ExerciseSession {

    /// Identity-preserving copy — the public initializers generate a fresh
    /// `id`, which would break references to the original exercise.
    fileprivate init(
        id: UUID,
        type: ExerciseType,
        equipment: Equipment?,
        equipmentSelection: ExerciseEquipmentSelection?,
        customName: String?,
        target: ExerciseTarget?,
        weight: WeightConfiguration?,
        info: String?,
        plannedSets: [PlannedSet]?,
        perSide: Bool,
        isMaxEffort: Bool,
        maxEffortUnit: SetUnit?,
        segment: MovementSegment?,
        loadTiers: [LoadTier]?,
        complexParts: [ExerciseType]?
    ) {
        self.id = id
        self.type = type
        self.equipment = equipment
        self.equipmentSelection = equipmentSelection
        self.customName = customName
        self.target = target
        self.weight = weight
        self.info = info
        self.plannedSets = plannedSets
        self.perSide = perSide
        self.isMaxEffort = isMaxEffort
        self.maxEffortUnit = maxEffortUnit
        self.segment = segment
        self.loadTiers = loadTiers
        self.complexParts = complexParts
    }

    /// Re-resolves an `.unknown` exercise against the current catalog.
    /// On success `customName` is cleared — by invariant it carries the raw
    /// OCR/AI name only while the type is `.unknown`.
    public func rematchedAgainstCatalog() -> ExerciseSession? {
        guard type == .unknown, let rawName = customName else { return nil }
        let resolved = ExerciseType.resolve(rawName: rawName)
        guard resolved.type != .unknown else { return nil }
        return ExerciseSession(
            id: id,
            type: resolved.type,
            equipment: resolved.equipment ?? equipment,
            equipmentSelection: equipmentSelection,
            customName: nil,
            target: target,
            weight: weight,
            info: info,
            plannedSets: plannedSets,
            perSide: perSide,
            isMaxEffort: isMaxEffort,
            maxEffortUnit: maxEffortUnit,
            segment: segment,
            loadTiers: loadTiers,
            complexParts: complexParts
        )
    }
}

extension WorkoutSessionNew {

    /// Identity-preserving copy — see `ExerciseSession` note above.
    fileprivate init(
        id: UUID,
        name: String,
        type: ExerciseWorkoutType,
        timeCap: Int?,
        rounds: Int?,
        exercises: [ExerciseSession],
        interval: IntervalPlan?,
        notes: String?,
        everySeconds: Int?,
        repScheme: [Int]?,
        fitnessRun: FitnessRunPlan?,
        openLadder: OpenLadderPlan?
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.timeCap = timeCap
        self.rounds = rounds
        self.exercises = exercises
        self.interval = interval
        self.notes = notes
        self.everySeconds = everySeconds
        self.repScheme = repScheme
        self.fitnessRun = fitnessRun
        self.openLadder = openLadder
    }

    /// Returns a copy with all `.unknown` exercises re-resolved.
    public func rematchedAgainstCatalog() -> WorkoutSessionNew? {
        var changed = false
        let rematchedExercises = exercises.map { exercise -> ExerciseSession in
            guard let rematched = exercise.rematchedAgainstCatalog() else { return exercise }
            changed = true
            return rematched
        }
        guard changed else { return nil }
        return WorkoutSessionNew(
            id: id,
            name: name,
            type: type,
            timeCap: timeCap,
            rounds: rounds,
            exercises: rematchedExercises,
            interval: interval,
            notes: notes,
            everySeconds: everySeconds,
            repScheme: repScheme,
            fitnessRun: fitnessRun,
            openLadder: openLadder
        )
    }
}

extension TrainingSession {

    /// Returns a copy with all `.unknown` exercises across all WODs and the warm-up and cool-down blocks re-resolved.
    public func rematchedAgainstCatalog() -> TrainingSession? {
        var changed = false
        let rematchedWorkouts = workouts.map { workout -> WorkoutSessionNew in
            guard let rematched = workout.rematchedAgainstCatalog() else { return workout }
            changed = true
            return rematched
        }
        var warmUp = warmUp
        if let rematched = warmUp?.block?.rematchedAgainstCatalog() {
            warmUp?.block = rematched
            changed = true
        }
        var coolDown = coolDown
        if let rematched = coolDown?.block?.rematchedAgainstCatalog() {
            coolDown?.block = rematched
            changed = true
        }
        guard changed else { return nil }
        return TrainingSession(
            id: id,
            date: date,
            title: title,
            activity: activity,
            location: location,
            warmUp: warmUp,
            workouts: rematchedWorkouts,
            coolDown: coolDown,
            teamPlanId: teamPlanId
        )
    }
}
