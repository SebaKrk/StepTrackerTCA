//
//  ScannedBoard+Mapper.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 29/10/2026.
//

import Foundation

extension ScannedBoard {

    /// Converts the scanned board into a plan the editor, session and Summary understand.
    ///
    /// The board carries no date, so the session is dated to the scan moment —
    /// the user adjusts it in the editor when the plan is for another day.
    public func toTrainingSession(scanDate: Date = Date()) -> TrainingSession {
        let warmUp = sections.first { $0.kind == .warmup }.map { section in
            WarmUpSession(goal: .timeLimit, time: section.writtenMinutes, description: section.boardText, block: section.sideBlock, order: section.sideOrder)
        }
        let coolDown = sections.first { $0.kind == .cooldown }.map { section in
            CoolDownSession(goal: .timeLimit, time: section.writtenMinutes, description: section.boardText, block: section.sideBlock, order: section.sideOrder)
        }
        var workouts = Self.carryingLoadsAcrossBlocks(workoutSections.map { $0.toWorkoutSessionNew() })
        if classTimeCapMin > 0, let first = workouts.first {
            // Informational only: a class budget is never a block cap.
            workouts[0] = first.appendingNote("Class budget \(Self.minutes(classTimeCapMin)) min")
        }
        return TrainingSession(
            date: scanDate,
            title: title.isEmpty ? "Workout" : title,
            activity: WorkoutActivityType(rawValue: activity) ?? .crossTraining,
            location: .indoor,
            warmUp: warmUp,
            workouts: workouts,
            coolDown: coolDown
        )
    }

    fileprivate static func minutes(_ value: Double) -> Int {
        value.rounded(.up).safeInt
    }

    /// A board writes a lift's load once; the same lift with the same equipment in a later block without one takes it, and says where from.
    private static func carryingLoadsAcrossBlocks(_ workouts: [WorkoutSessionNew]) -> [WorkoutSessionNew] {
        /// One lift as the board names it: a dumbbell snatch never lends its load to a barbell one.
        struct Lift: Hashable {

            /// The movement.
            let type: ExerciseType

            /// The equipment the board named with it.
            let equipment: Equipment?
        }

        var lastLoaded: [Lift: (exercise: ExerciseSession, block: String)] = [:]
        return workouts.map { workout in
            var draft = WorkoutSessionDraft(workout: workout)
            draft.exercises = workout.exercises.map { exercise in
                let lift = Lift(type: exercise.type, equipment: exercise.equipment)
                guard exercise.type != .unknown,
                      exercise.weight == nil,
                      exercise.loadTiers == nil,
                      exercise.plannedSets == nil,
                      let source = lastLoaded[lift],
                      !source.block.isEmpty
                else { return exercise }
                var carried = ExerciseSessionDraft(exercise: exercise)
                carried.weight = source.exercise.weight
                carried.loadTiers = source.exercise.loadTiers
                carried.info = [carried.info, String(localized: "Load as in \(source.block)", bundle: .module)]
                    .filter { !$0.isEmpty }
                    .joined(separator: "\n")
                return ExerciseSession(id: exercise.id, draft: carried)
            }
            // Only kilograms carry: a percent tier means nothing without the athlete's max. Sources count from the next block on.
            for exercise in workout.exercises where exercise.type != .unknown && exercise.weight != nil {
                lastLoaded[Lift(type: exercise.type, equipment: exercise.equipment)] = (exercise, workout.name)
            }
            return WorkoutSessionNew(id: workout.id, draft: draft)
        }
    }
}

// MARK: - Section

extension ScannedSection {

    fileprivate var writtenMinutes: Int? {
        writtenDurationMin > 0 ? ScannedBoard.minutes(writtenDurationMin) : nil
    }

    fileprivate var boardText: String {
        text.isEmpty ? name : text
    }

    /// The board's block-or-routine order; `nil` keeps the plan's default layout.
    fileprivate var sideOrder: SideBlockOrder? {
        sideBlockFirst.map { $0 ? .blockFirst : .notesFirst }
    }

    /// The warm-up or cool-down block, built like a workout block; nil unless the board names a format and movements.
    fileprivate var sideBlock: WorkoutSessionNew? {
        format == .none || movements.isEmpty ? nil : toWorkoutSessionNew()
    }

    /// A board writes a bar complex's load once; a repeat of the same complex in the block carries it too.
    private static func carryingComplexLoad(_ exercises: [ExerciseSession]) -> [ExerciseSession] {
        var loaded: [[ExerciseType]: ExerciseSession] = [:]
        return exercises.map { exercise in
            guard let parts = exercise.complexParts else { return exercise }
            if exercise.weight != nil || exercise.loadTiers != nil {
                loaded[parts] = exercise
                return exercise
            }
            guard let source = loaded[parts] else { return exercise }
            var draft = ExerciseSessionDraft(exercise: exercise)
            draft.weight = source.weight
            draft.loadTiers = source.loadTiers
            return ExerciseSession(id: exercise.id, draft: draft)
        }
    }

    fileprivate func toWorkoutSessionNew() -> WorkoutSessionNew {
        // An open ladder has no last rung to expand into sets; the score writes the reps instead.
        let openLadder = repSchemeContinues ? OpenLadderPlan(writtenRungs: repScheme) : nil
        let closedLadder = openLadder == nil ? repScheme : []
        let exercises = Self.carryingComplexLoad(movements.map { $0.toExerciseSession(repScheme: closedLadder) })
        let type = workoutType(firstExercise: exercises.first)
        let cap = timeCapMin > 0
            ? ScannedBoard.minutes(timeCapMin)
            : (type.isTimerRequired ? type.defaultTimeCapMinutes : nil)
        let interval: IntervalPlan? = (type == .intervals && workSec > 0)
            ? IntervalPlan(workSeconds: workSec, restSeconds: restSec, rounds: max(roundCount, 1))
            : nil
        return WorkoutSessionNew(
            name: displayName,
            type: type,
            timeCap: cap,
            rounds: rounds(for: type),
            exercises: exercises,
            interval: interval,
            notes: combinedNotes,
            everySeconds: type == .emom ? (everySec > 0 ? everySec : 60) : nil,
            repScheme: closedLadder.isEmpty ? nil : closedLadder,
            fitnessRun: (runBeforeEachMeters > 0 && !exercises.isEmpty)
                ? FitnessRunPlan(runMeters: runBeforeEachMeters)
                : nil,
            openLadder: openLadder
        )
    }

    /// Format decides the block type; kind only breaks the tie for untimed work.
    private func workoutType(firstExercise: ExerciseSession?) -> ExerciseWorkoutType {
        if kind == .mobility { return .mobility }
        switch format {
        case .forTime: return .forTime
        case .amrap, .maxEffort: return .amrap
        // Death By has no plan type of its own; the clock beat is what the session needs.
        case .emom, .deathBy: return .emom
        case .tabata: return .tabata
        case .intervals: return .intervals
        case .roundsUntimed: return .strength
        case .none:
            // A set table the board wrote out is set work, whatever kind the model picked.
            let writesSets = movements.contains { movement in
                movement.sets.contains { [.reps, .seconds, .meters, .calories].contains($0.unit) }
            }
            // A benchmark scored on time is for time even when the board has no header.
            if !writesSets, PRCatalog.benchmark(named: displayName)?.scoreType == .time { return .forTime }
            if kind == .conditioning, !writesSets { return .amrap }
            return firstExercise?.type.category == .olympicLifting ? .olympicWeightlifting : .strength
        }
    }

    private func rounds(for type: ExerciseWorkoutType) -> Int? {
        switch type {
        // An EMOM's roundCount is how many times the list is completed — written on the
        // board and needed for the session total. AMRAP's is unknowable by definition.
        case .forTime, .emom, .tabata, .strength, .olympicWeightlifting, .mobility:
            if roundCount > 0 { return roundCount }
            return (type == .forTime && !repScheme.isEmpty) ? repScheme.count : nil
        case .amrap, .intervals:
            return nil
        }
    }


    /// A benchmark the board labels a movement with names the block when the model kept the movement as the title.
    private var displayName: String {
        if let benchmark = labeledBenchmark, PRCatalog.benchmark(named: name) == nil { return benchmark.name }
        if !name.isEmpty { return name }
        if !label.isEmpty { return label }
        return kind.rawValue.capitalized
    }

    /// The benchmark a movement line is labelled with ("Clean and Jerk - Grace"); nil when no line carries one.
    private var labeledBenchmark: PRMovement? {
        movements
            .lazy
            .flatMap { [$0.rawName, $0.name] }
            .compactMap { ExerciseNameLabel.split($0)?.label }
            .compactMap { PRCatalog.benchmark(named: $0) }
            .first
    }

    // Doubts (`uncertain`) are not notes: the review card lists them as findings.
    private var combinedNotes: String? {
        var parts: [String] = []
        if !notes.isEmpty { parts.append(notes) }
        if restBetweenRoundsSec > 0 {
            parts.append(String(localized: "Rest \(restBetweenRoundsSec) s between rounds", bundle: .module))
        }
        return parts.isEmpty ? nil : parts.joined(separator: "\n")
    }
}

// MARK: - Movement

extension ScannedMovement {

    fileprivate func toExerciseSession(repScheme: [Int]) -> ExerciseSession {
        let resolved = ExerciseType.resolve(rawName: name.isEmpty ? rawName : name)
        #if DEBUG
        if resolved.type == .unknown, complexParts.isEmpty {
            print("⚠️ [BoardMapper] Unknown exercise '\(name)' (raw '\(rawName)') → using '.unknown'")
        }
        #endif
        let plannedSets = self.plannedSets(repScheme: repScheme)
        // A complex with a part the catalog does not know stays an ordinary movement, so no lift is silently lost.
        let parts = complexParts.map { ExerciseType.resolve(rawName: $0).type }
        let isComplex = !parts.isEmpty && !parts.contains(.unknown)
        return ExerciseSession(
            type: isComplex ? .unknown : resolved.type,
            equipment: isComplex ? nil : resolved.equipment,
            customName: isComplex
                ? String(localized: "Complex", bundle: .module)
                : resolved.type == .unknown ? (rawName.isEmpty ? name : rawName) : nil,
            target: plannedSets == nil ? target : nil,
            weight: weightConfiguration,
            info: info,
            plannedSets: plannedSets,
            perSide: perSide,
            isMaxEffort: maxEffort,
            maxEffortUnit: maxEffortUnit,
            segment: segment == .round ? nil : segment,
            loadTiers: loads.isEmpty ? nil : loads.map { $0.loadTier },
            complexParts: isComplex ? parts : nil
        )
    }

    /// What "max" counts here; reps stay unknown, as the scan fills them by default, so the movement decides.
    private var maxEffortUnit: SetUnit? {
        guard maxEffort else { return nil }
        switch targetUnit {
        case .calories: return .calories
        case .meters, .km: return .meters
        case .seconds: return .seconds
        case .reps, .minutes, .laps: return nil
        }
    }

    private var target: ExerciseTarget? {
        guard !maxEffort, targetValue > 0 else { return nil }
        let value = targetValue.safeInt
        switch targetUnit {
        case .reps: return .reps(value)
        case .seconds: return .seconds(value)
        case .minutes: return .minutes(value)
        case .meters: return .meters(value)
        case .km: return .meters((targetValue * 1000).safeInt)
        case .calories: return .calories(value)
        case .laps: return .laps(value)
        }
    }

    /// A written set scheme wins; a section ladder applies to every movement done each round.
    private func plannedSets(repScheme: [Int]) -> [PlannedSet]? {
        if !sets.isEmpty {
            return sets.map { set in
                PlannedSet(
                    reps: set.value.safeInt,
                    suggestedWeight: set.loadUnit.kilograms(set.load),
                    unit: set.unit == .reps ? nil : set.unit,
                    percentOfMax: set.loadUnit == .percentOfMax && set.load > 0 ? set.load : nil,
                    isMaxEffort: set.maxEffort
                )
            }
        }
        if !repScheme.isEmpty, segment == .round {
            // A fixed amount in metres, seconds or calories is the per-round work; the ladder must not replace it.
            if targetUnit.ladderUnit != nil, targetValue > 0 { return nil }
            return repScheme.map { PlannedSet(reps: $0, unit: targetUnit.ladderUnit) }
        }
        return nil
    }

    /// The session UI keeps one kg pair to the half kilo, as the set rows do; Rx wins, then a single load, then the first tier.
    private var weightConfiguration: WeightConfiguration? {
        let chosen = loads.first { $0.tier == .rx } ?? loads.first { $0.tier == .single } ?? loads.first
        guard let chosen, chosen.unit != .percentOfMax, chosen.unit != .percentOfBodyWeight else { return nil }
        let men = chosen.unit.kilograms(chosen.men).map { ($0 * 2).rounded() / 2 }
        let women = chosen.unit.kilograms(chosen.women).map { ($0 * 2).rounded() / 2 }
        guard men != nil || women != nil else { return nil }
        return WeightConfiguration(men: men, women: women ?? men)
    }

    /// Everything the plan shows as a hint under the movement and has no field of its own.
    private var info: String? {
        var parts: [String] = []
        if !sets.isEmpty { parts.append(setsSummary) }
        if repRangeMax > 0, targetValue > 0 { parts.append("\(targetValue.safeInt)-\(repRangeMax) reps") }
        if targetValueWomen > 0, targetValueWomen != targetValue {
            parts.append("\(targetValue.safeInt)/\(targetValueWomen.safeInt) \(targetUnit.rawValue)")
        }
        if maxEffort { parts.append("max effort") }
        if restAfterSetSec > 0 { parts.append("Rest: \(restAfterSetSec) s") }
        if !alternatives.isEmpty { parts.append("or " + alternatives.joined(separator: " / ")) }
        return parts.isEmpty ? nil : parts.joined(separator: "\n")
    }

    /// "4×8 @ 80 kg, 2×5 @ 70%" — consecutive identical sets collapse; a ladder stays "21-15-9".
    private var setsSummary: String {
        let labels = sets.map { $0.summary }
        let values = Set(labels)
        if values.count == labels.count, labels.count > 1, sets.allSatisfy({ $0.load == 0 }) {
            let ladder = sets.map { $0.maxEffort ? "max" : "\($0.value.safeInt)" }.joined(separator: "-")
            let units = Set(sets.map(\.unit))
            if units.count == 1, let unit = units.first, let suffix = unit.ladderSuffix { return "\(ladder) \(suffix)" }
            return ladder
        }
        var groups: [(label: String, count: Int)] = []
        for label in labels {
            if let last = groups.indices.last, groups[last].label == label {
                groups[last].count += 1
            } else {
                groups.append((label, 1))
            }
        }
        return groups.map { "\($0.count)×\($0.label)" }.joined(separator: ", ")
    }
}

// MARK: - Set / load helpers

extension SetUnit {
    /// Short unit label after a ladder's numbers; reps stay bare.
    fileprivate var ladderSuffix: String? {
        switch self {
        case .reps: nil
        case .meters: "m"
        case .seconds: "s"
        case .calories: "cal"
        }
    }
}

extension ScannedTargetUnit {
    /// The set unit a ladder rung carries; reps, km, minutes and laps have no matching set unit.
    fileprivate var ladderUnit: SetUnit? {
        switch self {
        case .calories: .calories
        case .meters: .meters
        case .seconds: .seconds
        case .reps, .km, .minutes, .laps: nil
        }
    }
}

extension ScannedSet {
    fileprivate var summary: String {
        let base = maxEffort ? "max" : (unit == .reps ? "\(value.safeInt)" : "\(value.safeInt) \(unit.rawValue)")
        switch loadUnit {
        case .none: return base
        case .kg: return "\(base) @ \(Self.number(load)) kg"
        case .lb: return "\(base) @ \(Self.number(load)) lb"
        case .percentOfMax: return "\(base) @ \(Self.number(load))%"
        case .percentOfBodyWeight: return "\(base) @ \(Self.number(load))% BW"
        }
    }

    fileprivate static func number(_ value: Double) -> String {
        value.rounded() == value ? "\(value.safeInt)" : "\(value)"
    }
}

extension ScannedLoad {
    fileprivate var loadTier: LoadTier {
        LoadTier(tier: tier, men: men > 0 ? men : nil, women: women > 0 ? women : nil, unit: unit)
    }

    fileprivate var summary: String {
        let pair = men == women || women == 0
            ? ScannedSet.number(men)
            : "\(ScannedSet.number(men))/\(ScannedSet.number(women))"
        let unitLabel: String = switch unit {
        case .percentOfMax: "%"
        case .percentOfBodyWeight: "% BW"
        case .kg, .lb, .pood: " \(unit.rawValue)"
        }
        switch tier {
        case .single: return pair + unitLabel
        case .rx: return "Rx \(pair)\(unitLabel)"
        case .rxPlus: return "Rx+ \(pair)\(unitLabel)"
        case .pro: return "Pro \(pair)\(unitLabel)"
        case .scaled: return "Scaled \(pair)\(unitLabel)"
        }
    }
}

extension ScannedLoadUnit {
    fileprivate func kilograms(_ value: Double) -> Double? {
        guard value > 0 else { return nil }
        switch self {
        case .kg: return value
        case .lb: return (value * 0.45359237 * 2).rounded() / 2
        case .percentOfMax, .percentOfBodyWeight, .none: return nil
        }
    }
}

extension LoadTier.Unit {
    fileprivate func kilograms(_ value: Double) -> Double? {
        guard value > 0 else { return nil }
        switch self {
        case .kg: return value
        case .lb: return value * 0.45359237
        case .pood: return value * 16
        case .percentOfMax, .percentOfBodyWeight: return nil
        }
    }
}

extension WorkoutSessionNew {
    fileprivate func appendingNote(_ note: String) -> WorkoutSessionNew {
        var draft = WorkoutSessionDraft(workout: self)
        draft.notes = [draft.notes, note].compactMap { $0 }.joined(separator: "\n")
        return WorkoutSessionNew(id: id, draft: draft)
    }
}
