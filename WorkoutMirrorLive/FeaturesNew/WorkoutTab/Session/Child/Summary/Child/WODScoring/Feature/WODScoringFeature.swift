//
//  WODScoringFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 27/06/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// One result card in the "Wyniki" section: holds the WOD's `result` plus the
/// card state machine (phase, completed/DNF status, drafts). The typed
/// `WodScoreResult` is built exclusively in `doneTapped` per the entry matrix;
/// drafts live beside the result so switching status never loses data (R-b).
@Reducer
struct WODScoringFeature {

    // MARK: - Card model

    /// Card lifecycle: plan visible with an empty score slot → inline editing →
    /// typed result frozen. The typed `WodScoreResult` is built ONLY in `doneTapped`.
    enum CardPhase: Equatable {
        case empty
        case editing
        case entered
    }

    /// Completed/not-finished segment (For Time with a cap only). Lives BESIDE
    /// the drafts — switching it never clears entered data (rule R-b).
    enum WodStatus: Equatable {
        case completed
        case notFinished
    }

    /// Note row lifecycle; the text itself lives in `result.note`.
    enum NoteRowState: Equatable {
        case empty
        case editing
        case saved
    }

    /// What one movement owes to an open ladder: the whole rounds, and the round in progress.
    struct LadderShare: Equatable {

        /// Reps from the rounds finished in full.
        let whole: Int

        /// Reps of the round in progress that reached this movement.
        let partial: Int
    }

    /// What the two counters of an unfinished or AMRAP card show.
    struct Counters: Equatable {

        /// Movements finished, or whole rounds.
        let rounds: Int

        /// What `rounds` counts up to; nil where the plan sets no ceiling.
        let roundsTotal: Int?

        /// Reps of the movement in progress, or of the round.
        let reps: Int

        /// What `reps` counts up to; nil where the plan cannot say.
        let repsTotal: Int?

        /// A larger step for `reps`; nil where one rep at a time is enough.
        let repsBigStep: Int?

        /// The movement the cap caught the athlete on; nil unless the card counts by movement.
        let movementName: String?

        /// The reps counter names its round, because a ladder's rounds differ in size.
        let namesRound: Bool

        /// The rounds tile; a lone movement has no round to count, only its own reps.
        var showsRounds = true
    }

    /// Which status control the card header carries. `nil` means none at all.
    enum StatusKind: Equatable {

        /// A frozen verdict once the card holds a result.
        case pill(WodStatus)

        /// A live choice between completed and not finished.
        case segment(WodStatus)
    }

    // MARK: - State

    @ObservableState
    struct State: Equatable, Identifiable {

        /// Stable index z `trainingSession.workouts[index]`. Source of truth dla `id`.
        /// Template'y są immutable po stworzeniu workout'u, więc indeks jest stabilny.
        let wodIndex: Int

        /// Wynik tego WOD'a — score, note, lista exercise inputs.
        var result: WorkoutSessionResult

        /// WOD type from the plan; falls back to `derivedWodType` for unplanned results.
        var wodType: ExerciseWorkoutType

        /// Time cap in minutes from the plan's `timeCap` field (never parsed from text).
        var capMinutes: Int?

        /// Planned round count (Tabata rows, "· N rund" chip). `nil` when absent.
        var rounds: Int?

        /// Rep ladder of the block ("10-9-8…1"); when present it derives the reps instead of the user.
        var repScheme: [Int]?

        /// Ladders of movements whose rungs differ from the block's, by row; a row missing here follows `repScheme`.
        var movementLadders: [Int: [Int]] = [:]

        /// The ladder one row follows: its own when the plan wrote one, else the block's.
        func ladder(forExerciseAt index: Int) -> [Int]? {
            movementLadders[index] ?? repScheme
        }

        /// The run done before every station; nil for an ordinary block.
        var fitnessRun: FitnessRunPlan?

        /// A ladder that keeps climbing past what the board wrote; nil for a block without one.
        var openLadder: OpenLadderPlan?

        /// Rows the open ladder speaks for: movements with no target or set scheme of their own.
        var openLadderIndices: [Int] {
            guard openLadder != nil else { return [] }
            return result.exercises.indices.filter { index in
                let exercise = result.exercises[index]
                return exercise.target == nil && exercise.sets?.isEmpty != false
            }
        }

        /// Most loose reps the round in progress holds before it is a whole round; nil where the plan cannot say.
        var maxExtraReps: Int? {
            if let openLadder {
                return max(0, openLadder.rung(at: dnfRounds) * openLadderIndices.count - 1)
            }
            if ladderDrivesReps, let repScheme, repScheme.indices.contains(dnfRounds) {
                // A movement outside the ladder has reps the rung does not count, so no ceiling is known.
                guard result.exercises.indices.allSatisfy({ ladderOwns(exerciseAt: $0) }) else { return nil }
                let round = result.exercises.indices.reduce(0) { total, index in
                    total + LadderScore.rung(of: ladder(forExerciseAt: index) ?? [], at: dnfRounds)
                }
                return max(0, round - 1)
            }
            return roundSize.map { max(0, $0 - 1) }
        }

        /// Reps one whole round holds; nil unless every movement states its share.
        var roundSize: Int? {
            Self.roundSize(of: roundSizes)
        }

        /// Most whole rounds an unfinished attempt holds; one more would be a finished workout.
        var maxRounds: Int? {
            guard capturesUnfinished, fitnessRun == nil, openLadder == nil else { return nil }
            if let repScheme, !repScheme.isEmpty { return max(0, repScheme.count - 1) }
            if let rounds, rounds > 1 { return rounds - 1 }
            return nil
        }

        /// The work is done once, top to bottom, so the athlete says which movement the cap caught them on.
        ///
        /// Only another way to state `dnfExtraReps`: the movements finished and the reps of the next one
        /// add up to the same loose reps, so the stored score does not change.
        var countsByMovement: Bool {
            countsByMovement(sizes: roundSizes)
        }

        /// Movements finished in full before the cap; the last one never counts, that would be a finished workout.
        var completedMovements: Int {
            completedMovements(sizes: roundSizes)
        }

        /// What the two counters show; the view reads it once, so the round is sized once per render.
        var counters: Counters {
            let sizes = roundSizes
            guard countsByMovement(sizes: sizes) else {
                // An open ladder keeps the plain counter it always had.
                let repsTotal = openLadder == nil ? maxExtraReps.map { $0 + 1 } : nil
                return Counters(
                    rounds: dnfRounds,
                    roundsTotal: maxRounds.map { $0 + 1 },
                    reps: dnfExtraReps,
                    repsTotal: repsTotal,
                    repsBigStep: openLadder == nil ? Self.bigStep(countingTo: repsTotal) : nil,
                    movementName: nil,
                    namesRound: openLadder != nil || ladderDrivesReps
                )
            }
            let completed = completedMovements(sizes: sizes)
            return Counters(
                rounds: completed,
                roundsTotal: sizes.count,
                reps: dnfExtraReps - sizes.prefix(completed).reduce(0, +),
                repsTotal: sizes[completed],
                repsBigStep: Self.bigStep(countingTo: sizes[completed]),
                movementName: result.exercises[completed].displayName,
                namesRound: false,
                showsRounds: sizes.count > 1
            )
        }

        private func countsByMovement(sizes: [Int]) -> Bool {
            capturesUnfinished && (rounds ?? 1) <= 1 && dnfRounds == 0 && !sizes.isEmpty && Self.roundSize(of: sizes) != nil
        }

        private func completedMovements(sizes: [Int]) -> Int {
            var left = dnfExtraReps
            var completed = 0
            for size in sizes.dropLast() {
                guard left >= size else { break }
                left -= size
                completed += 1
            }
            return completed
        }

        /// `roundSizes` holds a zero for every movement the round does not speak for, so one zero means no known size.
        private static func roundSize(of sizes: [Int]) -> Int? {
            guard !sizes.isEmpty, sizes.allSatisfy({ $0 > 0 }) else { return nil }
            return sizes.reduce(0, +)
        }

        /// A count nobody can size may be long, so it gets the step too; a short one does not need it.
        private static func bigStep(countingTo total: Int?) -> Int? {
            guard let total else { return 10 }
            if total >= 200 { return 50 }
            return total >= 20 ? 10 : nil
        }

        /// What each row owes to the whole rounds and to the round in progress, counted in board order.
        var openLadderShares: [Int: LadderShare] {
            guard let openLadder else { return [:] }
            let rungs = openLadder.rungs(count: dnfRounds + 1)
            let whole = rungs.prefix(dnfRounds).reduce(0, +)
            var shares: [Int: LadderShare] = [:]
            for (position, index) in openLadderIndices.enumerated() {
                let total = LadderScore.reps(
                    ladder: rungs,
                    movementIndex: position,
                    completedRounds: dnfRounds,
                    extraReps: dnfExtraReps
                )
                shares[index] = LadderShare(whole: whole, partial: total - whole)
            }
            return shares
        }

        /// The row whose fields are open in a fitness run card; every other row reads as text.
        var editedExerciseIndex: Int?

        /// Sets whose load was copied down from a set above, not typed; only these follow a later edit.
        var copiedWeightSetIds: Set<UUID> = []

        /// Highest minute the time wheels offer; a fitness run outlasts the 99 minutes of an uncapped WOD.
        var maxDraftMinutes: Int {
            capMinutes ?? (fitnessRun == nil ? 99 : 240)
        }

        /// The row holding the whole run of a fitness run; the results builder writes it first.
        var runRowIndex: Int? {
            guard fitnessRun != nil, let first = result.exercises.first, first.exerciseType == .running else { return nil }
            return 0
        }

        /// Result rows holding the stations of a fitness run: everything after the run row.
        var stationIndices: Range<Int> {
            ((runRowIndex ?? -1) + 1)..<result.exercises.count
        }

        /// Stations of a fitness run; zero for an ordinary block.
        var stationCount: Int {
            fitnessRun == nil ? 0 : stationIndices.count
        }

        /// The station an unfinished fitness run stopped on, as a result row.
        var interruptedExerciseIndex: Int? {
            guard fitnessRun != nil, capturesUnfinished else { return nil }
            let index = stationIndices.lowerBound + dnfRounds
            return stationIndices.contains(index) ? index : nil
        }

        /// Rows whose entered value or load no longer matches the plan.
        var changedExerciseIndices: Set<Int> {
            Set(result.exercises.indices.filter { index in
                let exercise = result.exercises[index]
                return exercise.actualReps != exercise.plannedReps || exercise.actualWeight != exercise.plannedWeight
            })
        }

        /// The rounds tiles are capturing an attempt the cap cut short, not a plain score.
        var capturesUnfinished: Bool {
            wodType == .forTime && wodStatus == .notFinished
        }

        /// What this card asks for right now; a capped For Time turns into rounds and
        /// reps the moment it is marked unfinished, and a block of nothing but "max"
        /// movements asks for one total instead of rounds.
        var scoreEntry: ScoreEntryKind {
            if capturesUnfinished { return .roundsAndReps }
            return isMaxEffortBlock ? .totalPerMovement : wodType.scoreEntryKind
        }

        /// An AMRAP whose movements are all "max": there are no rounds to count.
        var isMaxEffortBlock: Bool {
            wodType == .amrap
                && !result.exercises.isEmpty
                && result.exercises.allSatisfy { $0.maxEffortUnit != nil }
        }

        /// The unit a "max" block's total is counted in, read from its movements; `nil` when they disagree.
        var maxEffortTotalUnit: SetUnit? {
            guard !result.exercises.isEmpty, result.exercises.allSatisfy({ $0.maxEffortUnit != nil }) else { return nil }
            let units = Set(result.exercises.compactMap(\.maxEffortUnit))
            return units.count == 1 ? units.first : nil
        }

        /// The status control the header carries, per the entry matrix.
        ///
        /// Read-only cards freeze the verdict instead of offering the choice again,
        /// and a card with nothing entered yet shows no verdict at all.
        ///
        /// The read-only branch below is unreachable today: `WorkoutResultsFeature.readOnly`
        /// builds cards without a cap, so the `where` never holds. Keep it until that
        /// factory passes the plan through; do not "maintain" it as live behaviour.
        var statusKind: StatusKind? {
            switch wodType {
            // A fitness run has no cap to miss, yet an athlete can still stop short of the last station.
            case .forTime where capMinutes != nil || fitnessRun != nil:
                if isReadOnly { return phase == .entered ? .pill(isDNF ? .notFinished : .completed) : nil }
                return .segment(wodStatus)
            case .forTime, .emom, .tabata, .mobility:
                return phase == .entered ? .pill(.completed) : nil
            case .strength, .olympicWeightlifting, .amrap, .intervals:
                return nil
            }
        }

        /// The ladder owns the reps, so the editor shows them instead of asking for them.
        var ladderDrivesReps: Bool {
            repScheme?.isEmpty == false && wodType == .forTime && wodStatus == .notFinished
        }

        /// Every round holds the same work, so the score tiles imply each movement's total.
        ///
        /// A ladder speaks first where it has something to say: its rounds shrink, and
        /// the flat arithmetic here would read them all as the first rung.
        var roundDrivesReps: Bool {
            // The stations of a fitness run are done once each, never multiplied by a round count,
            // and an open ladder changes its round every time.
            guard fitnessRun == nil, openLadder == nil else { return false }
            guard repScheme?.isEmpty != false else { return false }
            switch wodType {
            case .amrap: return true
            case .forTime: return wodStatus == .notFinished
            default: return false
            }
        }

        /// One round's work per movement in board order; zero where the round does not speak for it.
        var roundSizes: [Int] {
            result.exercises.indices.map { index in
                roundOwns(exerciseAt: index) ? (result.exercises[index].target?.count ?? 0) : 0
            }
        }

        /// Where an unfinished attempt stopped: one past the last movement holding data.
        ///
        /// The card draws its time-limit separator here and mutes what follows, so the
        /// rule belongs beside the result rather than in the view that renders it.
        var dnfCutoffIndex: Int {
            let lastWithData = result.exercises.lastIndex { exercise in
                exercise.actualWeight != nil || exercise.actualReps != nil
            }
            return lastWithData.map { $0 + 1 } ?? result.exercises.count
        }

        /// Movements whose reps the score currently writes.
        ///
        /// A property, not a method: the view reaches state through the store's
        /// key-path lookup, which cannot call one.
        var derivedRepsIndices: Set<Int> {
            Set(result.exercises.indices.filter { index in
                (ladderDrivesReps && ladderOwns(exerciseAt: index)) || roundOwns(exerciseAt: index)
            })
            .union(openLadderIndices)
        }

        /// Whether this exercise follows the block's ladder rather than a scheme of its own.
        ///
        /// A movement the ladder speaks for carries no target: the results builder writes
        /// its planned total as a bare number summed from the rungs. One that states a
        /// target of its own means something else and keeps its unit suffix, which after
        /// the save is all that marks calories as calories.
        func ladderOwns(exerciseAt index: Int) -> Bool {
            guard let ladder = ladder(forExerciseAt: index), result.exercises.indices.contains(index) else { return false }
            let exercise = result.exercises[index]
            guard exercise.target == nil else { return false }
            return Int(exercise.plannedReps ?? "") == ladder.reduce(0, +)
        }

        /// Whether this movement's total follows the block's rounds rather than the athlete's typing.
        ///
        /// A movement with written sets carries a total of its own, and a `.rounds` or
        /// `.laps` target counts the block itself rather than the work inside it.
        func roundOwns(exerciseAt index: Int) -> Bool {
            guard roundDrivesReps, result.exercises.indices.contains(index) else { return false }
            let exercise = result.exercises[index]
            guard exercise.sets?.isEmpty != false, let target = exercise.target else { return false }
            switch target {
            case .rounds, .laps:
                return false
            case .reps, .calories, .meters, .seconds, .minutes:
                return target.count > 0
            }
        }

        /// ActivityDetails renders cards without editing affordances.
        var isReadOnly: Bool = false

        var phase: CardPhase = .empty
        var wodStatus: WodStatus = .completed

        // Drafts live beside the result and survive status switches (rule R-b).
        var draftMinutes: Int = 0
        var draftSeconds: Int = 0
        var dnfRounds: Int = 0
        var dnfExtraReps: Int = 0
        var noteState: NoteRowState = .empty

        /// A read-only card keeps the note row only when there is a note to read.
        var noteIsHidden: Bool { isReadOnly && noteState != .saved }

        var id: Int { wodIndex }

        var draftTotalSeconds: Int { draftMinutes * 60 + draftSeconds }

        /// Rule R-a: soft cap validation — suggests "Nieukończony", never blocks.
        var exceedsCap: Bool {
            guard wodType == .forTime, let capMinutes, wodStatus == .completed else { return false }
            return draftTotalSeconds > capMinutes * 60
        }

        /// A For Time WOD stored as `.amrap` means the cap cut it off (DNF). A
        /// genuine AMRAP is `wodType == .amrap` and is never a DNF — even though
        /// it also has a time limit, so the cap alone must NOT flag it.
        var isDNF: Bool {
            guard case .amrap = result.scoreResult else { return false }
            return wodType == .forTime
        }

        init(
            wodIndex: Int,
            result: WorkoutSessionResult,
            wodType: ExerciseWorkoutType? = nil,
            capMinutes: Int? = nil,
            rounds: Int? = nil,
            repScheme: [Int]? = nil,
            movementLadders: [Int: [Int]] = [:],
            fitnessRun: FitnessRunPlan? = nil,
            openLadder: OpenLadderPlan? = nil,
            isReadOnly: Bool = false,
            wasScored: Bool = false
        ) {
            self.wodIndex = wodIndex
            self.result = result
            self.wodType = wodType ?? result.derivedWodType
            self.capMinutes = capMinutes
            self.rounds = rounds
            self.repScheme = repScheme
            self.movementLadders = movementLadders
            self.fitnessRun = fitnessRun
            self.openLadder = openLadder
            self.isReadOnly = isReadOnly
            // `.completed` is ambiguous — both "nothing entered yet" and a
            // confirmed EMOM/Tabata result. `wasScored` (card built from a saved
            // result, not a fresh plan) disambiguates so a saved EMOM/Tabata
            // keeps its ✓ instead of reverting to the empty slot.
            self.phase = (wasScored || result.scoreResult != .completed) ? .entered : .empty
            self.noteState = result.note.isEmpty ? .empty : .saved
            if case let .amrap(rounds, extraReps) = result.scoreResult,
               self.wodType == .forTime {
                self.wodStatus = .notFinished
                self.dnfRounds = rounds
                self.dnfExtraReps = extraReps
            }
        }
    }

    // MARK: - Action

    @CasePathable
    enum Action: ViewAction {

        case view(View)

        @CasePathable
        enum View {

            /// Opens inline editing (`phase → .editing`) and seeds drafts from the current result.
            case startEditingTapped

            /// Builds the typed `WodScoreResult` per the entry matrix; empty input
            /// returns the card to the empty slot (rule R-c).
            case doneTapped

            /// Completed/Nieukończony segment change — touches ONLY `wodStatus`, drafts survive (R-b).
            case setStatus(WodStatus)

            /// Rule R-a hint action ("Oznaczyć jako Nieukończony?") shown when the draft time exceeds the cap.
            case markNotFinishedFromHint

            /// DNF/AMRAP tiles — completed rounds stepper.
            case updateRounds(Int)

            /// DNF/AMRAP tiles — extra reps stepper.
            case updateExtraReps(Int)

            /// For Time mm:ss picker — minutes wheel (clamped to the cap).
            case updateDraftMinutes(Int)

            /// For Time mm:ss picker — seconds wheel (0–59).
            case updateDraftSeconds(Int)

            /// Strength set table inline editing — reps cell of one set.
            case updateSetReps(exerciseIndex: Int, setIndex: Int, text: String)

            /// Strength set table inline editing — weight cell of one set.
            case updateSetWeight(exerciseIndex: Int, setIndex: Int, text: String)

            /// Strength set table — adds a set under the last one, e.g. one more climb toward a max.
            case addSet(exerciseIndex: Int)

            /// Strength set table — removes the last set; the first one always stays.
            case removeLastSet(exerciseIndex: Int)

            /// Per-exercise actual reps field (non-set-based exercises).
            case updateExerciseReps(exerciseIndex: Int, text: String)

            /// Per-exercise actual weight field (non-set-based exercises).
            case updateExerciseWeight(exerciseIndex: Int, text: String)

            /// Tap on a row of a fitness run card — opens its fields, or closes them when already open.
            case exerciseRowTapped(Int)

            /// "+ Dodaj notatkę" — opens the note field.
            case addNoteTapped

            /// Live note text updates (text lives in `result.note`).
            case updateNote(String)

            /// Keyboard Done — freezes the note row (never clears the text).
            case commitNote

            /// Tap on a saved note re-opens editing.
            case savedNoteTapped
        }
    }

    // MARK: - Dependencies

    /// Ids for sets the athlete adds.
    @Dependency(\.uuid) var uuid

    // MARK: - Reducer

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            // A read-only card offers no controls, so nothing the view sends may change it.
            // Scoped to `.view` on purpose: a later `.delegate` must not fall under it.
            if case .view = action, state.isReadOnly { return .none }

            switch action {

            case .view(.startEditingTapped):
                state.phase = .editing
                switch state.result.scoreResult {
                case let .forTime(time):
                    state.draftMinutes = Int(time) / 60
                    state.draftSeconds = Int(time) % 60
                case let .amrap(rounds, extraReps):
                    state.dnfRounds = rounds
                    state.dnfExtraReps = extraReps
                default:
                    // Fresh For Time entry seeds the picker at the cap so the user
                    // scrolls DOWN to their finish time (fewer taps than from 0:00).
                    if state.wodType == .forTime, let cap = state.capMinutes {
                        state.draftMinutes = cap
                        state.draftSeconds = 0
                    }
                }
                return .none

            case .view(.doneTapped):
                switch state.scoreEntry {
                case .sets:
                    let setWeights = state.result.exercises.flatMap { $0.sets ?? [] }.compactMap(\.weight)
                    let singleWeights = state.result.exercises.compactMap(\.actualWeight)
                    let maxWeight = (setWeights + singleWeights).max()
                    state.result.scoreResult = maxWeight.map { .forLoad(weight: $0) } ?? .completed
                    // Bodyweight sets carry reps only, and a "max" movement is one typed total; both are results to show.
                    let hasReps = state.result.exercises.contains {
                        ($0.sets ?? []).contains { $0.reps > 0 || ($0.meters ?? 0) > 0 } || !($0.actualReps ?? "").isEmpty
                    }
                    state.phase = maxWeight == nil && !hasReps ? .empty : .entered

                case .time:
                    let seconds = state.draftTotalSeconds
                    state.result.scoreResult = seconds > 0 ? .forTime(time: TimeInterval(seconds)) : .completed
                    state.phase = seconds > 0 ? .entered : .empty

                case .roundsAndReps:
                    // A capped For Time keeps its DNF score even at zero — the status
                    // segment has already said the athlete did not finish.
                    let scored = state.dnfRounds > 0 || state.dnfExtraReps > 0 || state.capturesUnfinished
                    state.result.scoreResult = scored
                        ? .amrap(rounds: state.dnfRounds, extraReps: state.dnfExtraReps)
                        : .completed
                    state.phase = scored ? .entered : .empty

                case .totalPerMovement:
                    // The headline is the sum of the per-movement fields — the team board
                    // ranks both formats by total reps. Nothing entered → just confirmed.
                    let total = state.result.exercises.reduce(0) { sum, exercise in
                        sum + (Int((exercise.actualReps ?? "").prefix(while: \.isNumber)) ?? 0)
                    }
                    state.result.scoreResult = total > 0 ? .forReps(reps: total) : .completed
                    // A "max" block with nothing typed has no score to confirm, like an empty AMRAP.
                    state.phase = state.isMaxEffortBlock && total == 0 ? .empty : .entered

                case .confirmation:
                    // Mobility and intervals carry no load and no clock — done means done.
                    state.result.scoreResult = .completed
                    state.phase = .entered
                }
                return .none

            case let .view(.setStatus(status)):
                let cameFromNotFinished = state.wodStatus == .notFinished
                state.wodStatus = status
                // DNF needs the rounds picker right away — don't make the user
                // hunt for the edit button after flipping the status.
                if status == .notFinished, state.phase != .editing {
                    state.phase = .editing
                }
                // Only the way back is synced: flipping TO not-finished must not
                // stamp an untouched card with the steppers' zeroes.
                if status == .notFinished { seedUnfinishedStations(&state) }
                // A fitness run redraws its stations on the way in as well: the list is the score.
                if status == .completed || state.fitnessRun != nil { syncDerivedReps(&state) }
                if status == .completed, cameFromNotFinished { restorePlannedReps(&state) }
                return .none

            case .view(.markNotFinishedFromHint):
                state.wodStatus = .notFinished
                seedUnfinishedStations(&state)
                if state.fitnessRun != nil { syncDerivedReps(&state) }
                return .none

            case let .view(.updateRounds(rounds)):
                if state.countsByMovement {
                    let sizes = state.roundSizes
                    let completed = min(max(0, rounds), max(0, sizes.count - 1))
                    // A tap at either end changes nothing, and must not take the reps with it.
                    guard completed != state.completedMovements else { return .none }
                    // The reps belonged to the movement left behind, so the next one starts from none.
                    state.dnfExtraReps = sizes.prefix(completed).reduce(0, +)
                    syncDerivedReps(&state)
                    return .none
                }
                guard state.fitnessRun != nil else {
                    state.dnfRounds = min(max(0, rounds), state.maxRounds ?? .max)
                    // A shorter round of a ladder holds fewer loose reps than the one left.
                    if let maxExtraReps = state.maxExtraReps {
                        state.dnfExtraReps = min(state.dnfExtraReps, maxExtraReps)
                    }
                    syncDerivedReps(&state)
                    return .none
                }
                // The partial work belonged to the station left behind, so it goes with it.
                if let interrupted = state.interruptedExerciseIndex {
                    state.result.exercises[interrupted].actualReps = nil
                }
                state.dnfExtraReps = 0
                // Every station done is a finished run, which the other side of the segment says.
                state.dnfRounds = min(max(0, rounds), max(0, state.stationCount - 1))
                syncDerivedReps(&state)
                return .none

            case let .view(.updateExtraReps(reps)):
                if state.countsByMovement {
                    let sizes = state.roundSizes
                    let completed = state.completedMovements
                    // A full movement is said on the other counter, so this one stops a rep short.
                    let inMovement = min(max(0, reps), max(0, sizes[completed] - 1))
                    state.dnfExtraReps = sizes.prefix(completed).reduce(0, +) + inMovement
                    syncDerivedReps(&state)
                    return .none
                }
                state.dnfExtraReps = min(max(0, reps), state.maxExtraReps ?? .max)
                syncDerivedReps(&state)
                return .none

            case let .view(.updateDraftMinutes(minutes)):
                state.draftMinutes = min(max(0, minutes), state.maxDraftMinutes)
                return .none

            case let .view(.updateDraftSeconds(seconds)):
                state.draftSeconds = min(max(0, seconds), 59)
                return .none

            case let .view(.updateSetReps(exerciseIndex, setIndex, text)):
                guard state.result.exercises.indices.contains(exerciseIndex),
                      var sets = state.result.exercises[exerciseIndex].sets,
                      sets.indices.contains(setIndex)
                else { return .none }
                if state.result.exercises[exerciseIndex].setsCountMeters {
                    sets[setIndex].meters = Int(text) ?? 0
                } else {
                    sets[setIndex].reps = Int(text) ?? 0
                }
                state.result.exercises[exerciseIndex].sets = sets
                return .none

            case let .view(.updateSetWeight(exerciseIndex, setIndex, text)):
                guard state.result.exercises.indices.contains(exerciseIndex),
                      var sets = state.result.exercises[exerciseIndex].sets,
                      sets.indices.contains(setIndex)
                else { return .none }
                let weight = Double(text.replacingOccurrences(of: ",", with: "."))
                sets[setIndex].weight = weight
                state.copiedWeightSetIds.remove(sets[setIndex].id)
                // One load is typed once: it flows down until a set the athlete typed or the plan filled.
                for later in sets.indices where later > setIndex {
                    let id = sets[later].id
                    guard sets[later].weight == nil || state.copiedWeightSetIds.contains(id) else { break }
                    sets[later].weight = weight
                    state.copiedWeightSetIds.insert(id)
                }
                state.result.exercises[exerciseIndex].sets = sets
                return .none

            case let .view(.addSet(exerciseIndex)):
                guard state.result.exercises.indices.contains(exerciseIndex),
                      var sets = state.result.exercises[exerciseIndex].sets,
                      let last = sets.last
                else { return .none }
                // The count repeats, the load stays empty: climbing to a max changes only the load.
                sets.append(SetEntry(id: uuid(), reps: last.reps, meters: last.meters))
                state.result.exercises[exerciseIndex].sets = sets
                return .none

            case let .view(.removeLastSet(exerciseIndex)):
                guard state.result.exercises.indices.contains(exerciseIndex),
                      var sets = state.result.exercises[exerciseIndex].sets,
                      sets.count > 1
                else { return .none }
                let removed = sets.removeLast()
                state.copiedWeightSetIds.remove(removed.id)
                state.result.exercises[exerciseIndex].sets = sets
                return .none

            case let .view(.exerciseRowTapped(index)):
                state.editedExerciseIndex = state.editedExerciseIndex == index ? nil : index
                return .none

            case let .view(.updateExerciseReps(exerciseIndex, text)):
                guard state.result.exercises.indices.contains(exerciseIndex) else { return .none }
                for row in state.result.exercises.rowIndices(sharingGroupWith: exerciseIndex) {
                    state.result.exercises[row].actualReps = text.isEmpty ? nil : text
                }
                return .none

            case let .view(.updateExerciseWeight(exerciseIndex, text)):
                guard state.result.exercises.indices.contains(exerciseIndex) else { return .none }
                let weight = Double(text.replacingOccurrences(of: ",", with: "."))
                for row in state.result.exercises.rowIndices(sharingGroupWith: exerciseIndex) {
                    state.result.exercises[row].actualWeight = weight
                }
                return .none

            case .view(.addNoteTapped):
                state.noteState = .editing
                return .none

            case let .view(.updateNote(text)):
                state.result.note = text
                return .none

            case .view(.commitNote):
                // Collapsing never clears the text (old "defensive reset" bug).
                state.noteState = state.result.note.isEmpty ? .empty : .saved
                return .none

            case .view(.savedNoteTapped):
                state.noteState = .editing
                return .none
            }
        }
    }

    // MARK: - Derived reps

    /// Writes the reps the entered score implies, so the athlete states it once
    /// instead of restating it per movement.
    ///
    /// Called only where the athlete expressed a score — never on the flip to
    /// not-finished, which would stamp an untouched card with the steppers' zeroes.
    private func syncDerivedReps(_ state: inout State) {
        syncLadderReps(&state)
        syncRoundReps(&state)
        syncFitnessRunRows(&state)
        syncOpenLadderReps(&state)
    }

    /// A finished For Time did all of the plan, so a movement with an exact rep target goes back to it
    /// after an unfinished attempt wrote fewer; ladder and round movements are written by their own sync.
    private func restorePlannedReps(_ state: inout State) {
        guard state.wodType == .forTime else { return }
        for index in state.result.exercises.indices {
            let exercise = state.result.exercises[index]
            guard case .reps? = exercise.target, exercise.sets?.isEmpty != false,
                  !state.ladderOwns(exerciseAt: index), let planned = exercise.plannedReps
            else { continue }
            state.result.exercises[index].actualReps = planned
        }
    }

    /// An open ladder is scored by the two counters alone: every movement did the whole
    /// rounds in full, and the round in progress fills them in board order.
    private func syncOpenLadderReps(_ state: inout State) {
        for (index, share) in state.openLadderShares {
            state.result.exercises[index].actualReps = "\(share.whole + share.partial)"
        }
    }

    /// An untouched counter starts one station short of the end: counting from zero would
    /// empty every row on the flip, along with whatever the athlete had typed into them.
    private func seedUnfinishedStations(_ state: inout State) {
        guard state.fitnessRun != nil, state.dnfRounds == 0, state.dnfExtraReps == 0 else { return }
        state.dnfRounds = max(0, state.stationCount - 1)
    }

    /// A fitness run is scored by its list: finished stations hold their work, the one the
    /// athlete stopped on holds what was done of it, the rest hold nothing, and the run
    /// row counts one run per station reached.
    private func syncFitnessRunRows(_ state: inout State) {
        guard let fitnessRun = state.fitnessRun else { return }
        let stations = state.stationIndices
        let isFinished = state.wodStatus == .completed
        let finished = isFinished ? stations.count : min(state.dnfRounds, stations.count)
        let partial = isFinished ? 0 : state.dnfExtraReps

        for index in stations {
            let position = index - stations.lowerBound
            var exercise = state.result.exercises[index]
            if position < finished {
                // A station brought back keeps what the athlete typed; only an emptied one returns to the plan.
                if exercise.actualReps == nil {
                    exercise.actualReps = exercise.plannedReps
                    exercise.actualWeight = exercise.plannedWeight
                }
            } else if position == finished, partial > 0 {
                exercise.actualReps = exercise.target?.with(count: partial).compactString ?? "\(partial)"
                exercise.actualWeight = exercise.plannedWeight
            } else {
                exercise.actualReps = nil
                exercise.actualWeight = nil
            }
            state.result.exercises[index] = exercise
        }

        if let runRowIndex = state.runRowIndex {
            let runs = finished + (partial > 0 ? 1 : 0)
            state.result.exercises[runRowIndex].actualReps
                = ExerciseTarget.meters(fitnessRun.runMeters * runs).compactString
        }
    }

    /// A ladder's rounds shrink, so each movement's total is the sum of the rungs it reached.
    private func syncLadderReps(_ state: inout State) {
        guard state.wodType == .forTime,
              let ladder = state.repScheme, !ladder.isEmpty
        else { return }

        let ladders = state.result.exercises.indices.map { state.ladder(forExerciseAt: $0) ?? [] }
        for index in state.result.exercises.indices where state.ladderOwns(exerciseAt: index) {
            let reps = state.wodStatus == .completed
                ? ladders[index].reduce(0, +)
                : LadderScore.reps(
                    ladders: ladders,
                    movementIndex: index,
                    completedRounds: state.dnfRounds,
                    extraReps: state.dnfExtraReps
                )
            state.result.exercises[index].actualReps = "\(reps)"
        }
    }

    /// A flat block repeats one round, so each movement's total is its own share of
    /// the rounds plus whatever of the partial round reached it.
    ///
    /// The unit travels with the number: after the save the suffix is the only thing
    /// marking calories as calories.
    private func syncRoundReps(_ state: inout State) {
        guard state.roundDrivesReps else { return }
        let sizes = state.roundSizes

        for index in state.result.exercises.indices where state.roundOwns(exerciseAt: index) {
            let total = RoundScore.reps(
                roundSizes: sizes,
                movementIndex: index,
                completedRounds: state.dnfRounds,
                extraReps: state.dnfExtraReps
            )
            state.result.exercises[index].actualReps = state.result.exercises[index].target
                .map { $0.with(count: total).compactString }
        }
    }
}

private extension [ExerciseLogInput] {

    /// The row itself, plus every row of the same bar complex: one entry fills them all.
    func rowIndices(sharingGroupWith index: Int) -> [Int] {
        guard let group = self[index].complexGroup else { return [index] }
        return indices.filter { self[$0].complexGroup == group }
    }
}
