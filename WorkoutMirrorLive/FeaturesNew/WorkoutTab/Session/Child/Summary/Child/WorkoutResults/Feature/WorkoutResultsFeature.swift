//
//  WorkoutResultsFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 27/07/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// Portable "Wyniki" section — a container of per-WOD scoring cards.
/// Embedded editable in the Summary screen and read-only in ActivityDetails,
/// so both render workout results identically.
@Reducer
struct WorkoutResultsFeature {

    // MARK: - Dependency

    @Dependency(\.prEntryClient) var prEntryClient
    @Dependency(\.date.now) var now

    // MARK: - State

    @ObservableState
    struct State: Equatable {

        var cards: IdentifiedArrayOf<WODScoringFeature.State> = []

        /// Day of the workout — prefills the date of a suggested PR entry.
        var workoutDate: Date?

        /// Board-history snapshot backing the suggestion checks. A one-shot read
        /// on purpose — a live `@FetchAll` would break this State's Equatable
        /// (shared with the read-only ActivityDetails embed).
        var prEntries: [PREntry] = []

        /// Prefilled PR editor opened from a suggestion card.
        @Presents var prEditor: PREntryEditorFeature.State?

        /// Typed results for the save flow.
        var results: [WorkoutSessionResult] { cards.map(\.result) }

        /// Read-only embeds (ActivityDetails) never suggest.
        var isEditable: Bool { !cards.allSatisfy(\.isReadOnly) }

        /// "Add to the PR Board" candidates. Stored, not computed — recomputed
        /// in the reducer only when a card commits or the snapshot refreshes,
        /// never on the per-keystroke render path (IOS-00128 review).
        var prSuggestions: [PRSuggestion] = []

        /// Results of cards the user confirmed with Done — plan-prefilled set
        /// weights in untouched cards must never masquerade as lifted weights.
        var committedResults: [WorkoutSessionResult] {
            cards.filter { $0.phase == .entered }.map(\.result)
        }
    }

    // MARK: - Action

    @CasePathable
    enum Action: ViewAction {

        /// Per-card scoring actions (existing behavior).
        case cards(IdentifiedActionOf<WODScoringFeature>)

        /// Presentation actions of the prefilled PR editor sheet.
        case prEditor(PresentationAction<PREntryEditorFeature.Action>)

        /// Parent-sent trigger: cards just became editable (the view's one-shot
        /// `.task` can fire before they exist and must not be the only path).
        case loadPRSnapshot

        /// Fresh board snapshot (on appear and after the editor closes).
        case prEntriesLoaded([PREntry])

        /// Actions sent by the view.
        case view(View)

        @CasePathable
        enum View {

            /// Loads the board snapshot when the section appears.
            case task

            /// Opens the prefilled PR editor for one suggestion.
            case prSuggestionTapped(PRSuggestion)
        }
    }

    // MARK: - Reducer

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .view(.task), .loadPRSnapshot:
                guard state.isEditable else { return .none }
                return loadEntries()

            case let .view(.prSuggestionTapped(suggestion)):
                state.prEditor = PREntryEditorFeature.State(
                    movement: suggestion.movement,
                    now: now,
                    prefilledKilograms: suggestion.kilograms,
                    prefilledDate: state.workoutDate,
                    prefilledContext: .inWod
                )
                return .none

            case .prEditor(.dismiss):
                // Re-check after a possible save — a beaten suggestion vanishes.
                return loadEntries()

            case let .prEntriesLoaded(entries):
                state.prEntries = entries
                recomputeSuggestions(&state)
                return .none

            // The forEach child ran first, so the card's phase is already
            // updated when these commit/reopen actions reach this reducer.
            case .cards(.element(id: _, action: .view(.doneTapped))),
                 .cards(.element(id: _, action: .view(.startEditingTapped))):
                recomputeSuggestions(&state)
                return .none

            case .cards, .prEditor:
                return .none
            }
        }
        .forEach(\.cards, action: \.cards) {
            WODScoringFeature()
        }
        .ifLet(\.$prEditor, action: \.prEditor) {
            PREntryEditorFeature()
        }
    }

    private func loadEntries() -> Effect<Action> {
        .run { [prEntryClient] send in
            // Suggestions are optional sugar — a failed read stays silent.
            let entries = (try? await prEntryClient.fetchAll()) ?? []
            await send(.prEntriesLoaded(entries))
        }
    }

    private func recomputeSuggestions(_ state: inout State) {
        state.prSuggestions = state.isEditable
            ? PRSuggestionBuilder.suggestions(results: state.committedResults, entries: state.prEntries)
            : []
    }
}

// MARK: - Factories

extension WorkoutResultsFeature.State {

    /// Editable cards for the Summary screen. `existingResults` (edit flow from
    /// History) reuses saved results; otherwise fresh results are built from the plan.
    static func editable(
        trainingSession: TrainingSession,
        existingResults: [WorkoutSessionResult]? = nil,
        workoutDate: Date? = nil
    ) -> Self {
        let workouts = trainingSession.workouts
        let wasScored = existingResults != nil
        let results = existingResults ?? freshResults(from: workouts)
        var state = Self()
        state.workoutDate = workoutDate
        state.cards = IdentifiedArrayOf(
            uniqueElements: results.enumerated().map { index, result in
                let workout = workouts.indices.contains(index) ? workouts[index] : nil
                return WODScoringFeature.State(
                    wodIndex: index,
                    result: result,
                    wodType: workout?.type,
                    capMinutes: workout?.timeCap,
                    rounds: workout?.rounds,
                    repScheme: workout?.repScheme,
                    movementLadders: workout.map(Self.movementLadders(of:)) ?? [:],
                    fitnessRun: workout?.fitnessRun,
                    openLadder: workout?.openLadder,
                    wasScored: wasScored
                )
            }
        )
        return state
    }

    /// Rows whose planned rungs differ from the block's ladder ("45-36-27" under "15-12-9"), by row.
    ///
    /// Only a ladder as long as the block's counts: a shorter or longer list of sets is a set scheme, not rungs.
    private static func movementLadders(of workout: WorkoutSessionNew) -> [Int: [Int]] {
        guard let blockLadder = workout.repScheme, !blockLadder.isEmpty else { return [:] }
        var ladders: [Int: [Int]] = [:]
        // A complex spans one result row per part, so the row index runs ahead of the plan's index.
        var rowIndex = 0
        for exercise in workout.exercises {
            let rowCount = exercise.isComplex ? exercise.complexParts?.count ?? 1 : 1
            defer { rowIndex += rowCount }
            guard let sets = exercise.plannedSets, sets.count == blockLadder.count,
                  sets.allSatisfy({ ($0.unit ?? .reps) == .reps && !$0.isMaxEffort })
            else { continue }
            let rungs = sets.map(\.reps)
            if rungs != blockLadder {
                for offset in 0..<rowCount { ladders[rowIndex + offset] = rungs }
            }
        }
        return ladders
    }

    /// Read-only cards for ActivityDetails (type/cap derived from the saved result).
    static func readOnly(results: [WorkoutSessionResult]) -> Self {
        var state = Self()
        state.cards = IdentifiedArrayOf(
            uniqueElements: results.enumerated().map { index, result in
                WODScoringFeature.State(wodIndex: index, result: result, isReadOnly: true, wasScored: true)
            }
        )
        return state
    }

    /// The whole run of a fitness run as one result row, so the distance is stored once and counted.
    private static func fitnessRunRow(of workout: WorkoutSessionNew) -> ExerciseLogInput? {
        guard let fitnessRun = workout.fitnessRun, !workout.exercises.isEmpty else { return nil }
        let total = ExerciseTarget.meters(fitnessRun.totalRunMeters(stationCount: workout.exercises.count))
        return ExerciseLogInput(
            exerciseType: .running,
            category: ExerciseType.running.category,
            target: total,
            plannedReps: total.compactString,
            actualReps: total.compactString
        )
    }

    /// The result rows of one planned exercise: itself, or one row per part of a bar complex.
    ///
    /// Every part carries the unit's count and load, so each is stored, and counted in statistics, as its own movement.
    private static func rows(of exercise: ExerciseSession, from row: ExerciseLogInput) -> [ExerciseLogInput] {
        guard let parts = exercise.complexParts, !parts.isEmpty else { return [row] }
        let group = UUID()
        return parts.map { part in
            var partRow = row
            partRow.id = UUID()
            partRow.complexGroup = group
            partRow.exerciseType = part
            partRow.category = part.category
            partRow.unmatchedName = nil
            partRow.equipment = nil
            partRow.equipmentSelection = nil
            return partRow
        }
    }

    /// Reps, calories and metres in the plan are work to do; seconds and "max" are not.
    private static func plansCountedWork(_ exercise: ExerciseSession) -> Bool {
        guard exercise.maxEffortCountUnit == nil else { return false }
        if let sets = exercise.plannedSets, !sets.isEmpty {
            return sets.allSatisfy { ($0.unit ?? .reps) == .reps && !$0.isMaxEffort }
        }
        switch exercise.target {
        case .reps?, .calories?, .meters?: return true
        default: return false
        }
    }

    /// Fresh, empty results mapped from the plan (moved from SummaryFeature.setTrainingSession).
    private static func freshResults(from workouts: [WorkoutSessionNew]) -> [WorkoutSessionResult] {
        return workouts.map { workout -> WorkoutSessionResult in
            // A block of nothing but "max" work counted in one unit: one total, no rounds.
            let maxEffortUnits = workout.exercises.compactMap(\.maxEffortCountUnit)
            let isMaxEffortBlock = workout.type == .amrap
                && !workout.exercises.isEmpty
                && maxEffortUnits.count == workout.exercises.count
                && Set(maxEffortUnits).count == 1
            let exercises = workout.exercises.flatMap { exercise -> [ExerciseLogInput] in
                // Strength → structured plannedSets (reps×weight). Mobility → per-set
                // rows too, but reps-only and never round-derived. Everything else
                // (For Time / AMRAP / EMOM / Tabata) → one value field per exercise.
                let sets: [SetEntry]? = {
                    guard workout.type.keepsSetRows else { return nil }

                    if let planned = exercise.plannedSets, !planned.isEmpty {
                        // A timed set is a window to count reps in; mobility only confirms its holds.
                        let prefillsTimedSets = workout.type == .mobility
                        return planned.map {
                            let isReps = ($0.unit ?? .reps) == .reps
                            return SetEntry(reps: isReps || prefillsTimedSets ? $0.reps : 0, weight: $0.suggestedWeight)
                        }
                    }
                    // Rounds become rows rather than a factor — the pattern that keeps
                    // what is stored equal to what was done.
                    guard let rounds = workout.rounds else { return nil }
                    if case let .meters(distance)? = exercise.target {
                        return (0..<rounds).map { _ in SetEntry(reps: 0, meters: distance) }
                    }
                    let reps: Int
                    if case let .reps(r) = exercise.target { reps = r } else { reps = 0 }
                    return (0..<rounds).map { _ in SetEntry(reps: reps) }
                }()

                let weight = exercise.weight.flatMap { config in
                    config.men.map(Double.init) ?? config.women.map(Double.init)
                }

                // What is stored is always the whole block's work, so a round-based
                // target is multiplied out here instead of surviving as a factor.
                // Tabata totals, ladders and set tables are already whole, except an EMOM's
                // sets, which are one visit; an AMRAP's rounds are unknown until the athlete
                // scores them, and the score writes the reps then.
                let repeatsRounds = workout.type.multipliesTargetByRounds && exercise.plannedSets == nil
                let repeats = (repeatsRounds ? (workout.rounds ?? 1) : 1) * (exercise.perSide ? 2 : 1)
                let plannedTotal = exercise.target.map { $0.with(count: $0.count * repeats) }

                // A WOD rep ladder has no single target — its total is the planned rep count.
                let ladderTotal: String? = workout.type.isStrength
                    ? nil
                    : exercise.plannedSets.flatMap { sets in
                        // Seconds, metres and max sets are not a rep count, so they never add up to a plan.
                        let total = sets
                            .filter { ($0.unit ?? .reps) == .reps && !$0.isMaxEffort }
                            .reduce(0) { $0 + $1.reps }
                        let visits = workout.type == .emom ? (workout.rounds ?? 1) : 1
                        return total > 0 ? String(total * visits) : nil
                    }
                let repsLabel = plannedTotal?.compactString ?? ladderTotal

                let row = ExerciseLogInput(
                    exerciseType: exercise.type,
                    equipment: exercise.equipment,
                    equipmentSelection: exercise.equipmentSelection,
                    unmatchedName: exercise.customName,
                    category: exercise.type.category,
                    target: exercise.target,
                    maxEffortUnit: isMaxEffortBlock ? exercise.maxEffortCountUnit : nil,
                    plannedReps: repsLabel,
                    plannedWeight: weight,
                    actualWeight: sets == nil ? weight : nil,
                    // A block scored by totals starts empty unless the plan counts the movement
                    // itself: an interval or an unnamed count leaves nothing truthful to prefill.
                    actualReps: sets == nil
                        && (workout.type.scoreEntryKind != .totalPerMovement || Self.plansCountedWork(exercise))
                        ? repsLabel
                        : nil,
                    sets: sets
                )
                return Self.rows(of: exercise, from: row)
            }
            return WorkoutSessionResult(
                name: workout.name,
                description: workout.snapshotDescription,
                exercises: fitnessRunRow(of: workout).map { [$0] + exercises } ?? exercises
            )
        }
    }
}
