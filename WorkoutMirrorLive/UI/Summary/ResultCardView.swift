//
//  ResultCardView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 28/07/2026.
//

import ComposableArchitecture
import SharedModels
import SwiftUI

/// One result card driven by its own element store. Renders per phase (empty
/// slot → inline editor → frozen typed result) reading fields via dynamic
/// member, so fine-grained observation fires on every reducer mutation.
@ViewAction(for: WODScoringFeature.self)
struct ResultCardView: View {

    // MARK: - Properties

    @Bindable var store: StoreOf<WODScoringFeature>
    let accent: Color
    @Environment(\.summaryPalette) private var theme

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            phaseContent
            noteRow
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .summaryCard()
    }

    // MARK: - Structure

    private var header: some View {
        ResultCardHeader(
            kind: isStrength ? .strength : .wod,
            chipText: store.chipTitle,
            name: isStrength ? strengthHeaderName : nil,
            planSub: strengthHeaderSubtitle,
            capText: capText,
            status: store.statusKind,
            accent: accent,
            onStatusChange: { send(.setStatus($0)) }
        )
    }

    @ViewBuilder
    private var phaseContent: some View {
        switch store.phase {
        case .empty:
            emptyContent
        case .editing:
            editingContent
        case .entered:
            enteredContent
        }
    }

    // Plan visible above the slot; one primary action per card. Read-only cards never
    // reach this phase today — `WorkoutResultsFeature.readOnly` builds them as entered.
    @ViewBuilder
    private var emptyContent: some View {
        // A superset lists its movements up front; a single lift is named in the header.
        if !isStrength || store.isMultiExerciseStrength {
            ExerciseList(items: ladderItems(withValues: false), accent: accent)
        }
        if let hint = emptyHint {
            ScoreLine(kind: store.wodType.scoreLabel, variant: .empty(hint: hint))
        }
        if !store.isReadOnly {
            emptyActionButton
        }
    }

    private var editingContent: some View {
        InlineResultEditor(store: store, accent: accent)
    }

    // Frozen result; plan ladder stays visible. Tap re-opens editing.
    @ViewBuilder
    private var enteredContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let rounds = store.roundsBlockCount {
                roundsScoreLine(rounds)
            } else {
                enteredScoreLine
            }
            if isStrength {
                strengthTable
            } else {
                ExerciseList(items: ladderItems(withValues: true), accent: accent)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { send(.startEditingTapped) }
        // A read-only card has nothing to open, so it does not take the tap either.
        .allowsHitTesting(!store.isReadOnly)
    }

    private var noteRow: some View {
        NoteRow(
            state: store.noteState,
            text: store.result.note,
            onAdd: { send(.addNoteTapped) },
            onTextChange: { send(.updateNote($0)) },
            onCommit: { send(.commitNote) },
            onEditSaved: { send(.savedNoteTapped) }
        )
        // Hidden, not removed: the row keeps its slot so the card below does not shift.
        .opacity(store.noteIsHidden ? 0 : 1)
        .frame(height: store.noteIsHidden ? 0 : nil)
        .allowsHitTesting(!store.noteIsHidden)
        .accessibilityHidden(store.noteIsHidden)
    }

    // MARK: - Implementation

    private var emptyActionButton: some View {
        CardActionButton(title: store.emptyActionTitle) {
            send(.startEditingTapped)
        }
    }

    /// Rounds without a clock have no score to rank, so the line only names the block.
    private func roundsScoreLine(_ rounds: Int) -> some View {
        ScoreLine(
            kind: store.wodType.scoreLabel,
            variant: .filled(
                value: String(localized: "\(rounds) rounds", bundle: .main),
                detail: nil,
                isPR: false
            )
        )
    }

    @ViewBuilder
    private var enteredScoreLine: some View {
        switch store.result.scoreResult {
        case let .forTime(time):
            ScoreLine(
                kind: store.wodType.scoreLabel,
                variant: .filled(
                    value: timeText(Int(time)),
                    detail: store.capMinutes.map { String(localized: "limit \($0):00", bundle: .main) },
                    isPR: false
                )
            )

        case let .amrap(rounds, extraReps) where store.isDNF:
            ScoreLine(
                kind: String(localized: "Score · Time cap", bundle: .main),
                variant: .dnf(
                    value: store.capScoreText,
                    detail: rounds == 0
                        ? "· " + String(localized: "\(extraReps) reps", bundle: .main)
                        : String(localized: "· \(rounds) rounds + \(extraReps) reps", bundle: .main)
                )
            )

        case let .amrap(rounds, extraReps):
            ScoreLine(
                kind: store.wodType.scoreLabel,
                variant: .filled(
                    value: String(localized: "\(rounds) rounds + \(extraReps) reps", bundle: .main),
                    detail: nil,
                    isPR: false
                )
            )

        case .forLoad:
            if let top = heaviestSet {
                ScoreLine(
                    kind: String(localized: "Heaviest set", bundle: .main),
                    variant: .filled(
                        value: "\(top.weight.roundedWeightText) kg",
                        detail: heaviestSetDetail(top),
                        isPR: top.exercise.isPR
                    )
                )
            }

        case let .custom(text):
            ScoreLine(kind: store.wodType.scoreLabel, variant: .filled(value: text, detail: nil, isPR: false))

        case let .forReps(reps):
            ScoreLine(
                kind: store.wodType.scoreLabel,
                variant: .filled(
                    value: totalText(reps),
                    detail: String(localized: "total", bundle: .main),
                    isPR: false
                )
            )

        case .completed, .timeCap:
            // EMOM: the ✓ pill in the header is the whole story.
            EmptyView()
        }
    }

    /// The total with the unit its block counts in: calories for a "max cal" row, reps otherwise.
    private func totalText(_ total: Int) -> String {
        switch store.maxEffortTotalUnit {
        case .calories: String(localized: "\(total) cal", bundle: .main)
        case .meters: String(localized: "\(total) m", bundle: .main)
        case .seconds: String(localized: "\(total) s", bundle: .main)
        case .reps, nil: String(localized: "\(total) reps", bundle: .main)
        }
    }

    // One table per movement, so a superset shows every lift after "Done".
    @ViewBuilder
    private var strengthTable: some View {
        ForEach(store.result.exercises) { exercise in
            if let sets = exercise.sets {
                if store.isMultiExerciseStrength {
                    strengthSectionTitle(exercise)
                }
                SetTable(
                    sets: sets,
                    isEditing: false,
                    accent: accent,
                    isPR: exercise.isPR,
                    countsMeters: exercise.setsCountMeters,
                    showsWeight: store.wodType.takesWeight && exercise.offersWeightInSets,
                    onReps: { _, _ in },
                    onWeight: { _, _ in },
                    onAddSet: {},
                    onRemoveLastSet: {}
                )
            } else if let reps = exercise.actualReps.flatMap(enteredRepsDisplay) {
                maxEffortRow(exercise, value: reps)
            }
        }
    }

    /// A "max" movement has no sets, so its one typed total gets a row of its own after "Done".
    private func maxEffortRow(_ exercise: ExerciseLogInput, value: String) -> some View {
        HStack {
            Text(exercise.displayName)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.ink)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.ink)
        }
    }

    private func strengthSectionTitle(_ exercise: ExerciseLogInput) -> some View {
        HStack {
            Text(exercise.displayName)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(theme.ink)
            Spacer()
            if let plannedReps = exercise.plannedReps {
                Text(String(localized: "Plan: \(plannedReps)", bundle: .main))
                    .font(.caption)
                    .foregroundStyle(theme.inkSecondary)
            }
        }
    }

    // MARK: - Ladder mapping

    /// Builds ladder rows from the exercises; with values, actuals show
    /// weight/✓, and a DNF card gets the amber limit separator with muted
    /// rows below the cutoff.
    private func ladderItems(withValues: Bool) -> [ExerciseList.Item] {
        let exercises = store.result.exercises
        var items: [ExerciseList.Item] = []
        let cutoff = withValues && store.isDNF ? store.dnfCutoffIndex : exercises.count

        for (index, exercise) in exercises.enumerated() {
            if index == cutoff {
                items.append(.limit(text: String(localized: "limit \(store.capMinutes ?? 0):00", bundle: .main)))
            }
            let isMuted = index >= cutoff
            if let group = exercise.complexGroup {
                let isFirstOfGroup = index == 0 || exercises[index - 1].complexGroup != group || index == cutoff
                if isFirstOfGroup {
                    let parts = exercises[index...].prefix { $0.complexGroup == group }.prefix(max(cutoff - index, 1))
                    items.append(.exercise(complexRow(parts: Array(parts), withValues: withValues, isMuted: isMuted)))
                }
                continue
            }
            items.append(
                .exercise(
                    .init(
                        repPrefix: repPrefix(exercise.plannedReps),
                        name: exercise.displayName,
                        scaling: exercise.plannedWeight.map { "\($0.roundedWeightText) kg" },
                        equipment: exercise.equipmentCaption,
                        equipmentSymbol: exercise.equipmentSymbol,
                        actual: withValues && !isMuted ? actual(for: exercise) : .none,
                        isMuted: withValues ? isMuted : false
                    )
                )
            )
        }
        return items
    }

    /// One row for a bar complex: its parts under the name, the load and implement once.
    private func complexRow(parts: [ExerciseLogInput], withValues: Bool, isMuted: Bool) -> ExerciseList.Row {
        let first = parts[0]
        let partsLine = parts.map(\.displayName).joined(separator: " · ")
        let load = first.plannedWeight.map { "\($0.roundedWeightText) kg" }
        return .init(
            repPrefix: repPrefix(first.plannedReps),
            name: String(localized: "Complex", bundle: .main),
            scaling: [partsLine, load].compactMap { $0 }.joined(separator: " · "),
            equipment: first.equipmentCaption,
            equipmentSymbol: first.equipmentSymbol,
            actual: withValues && !isMuted ? actual(for: first) : .none,
            isMuted: withValues ? isMuted : false
        )
    }

    private func actual(for exercise: ExerciseLogInput) -> ExerciseList.Actual {
        if let weight = exercise.actualWeight {
            return weightActual(for: exercise, weight: weight)
        }
        // Set-based rows outside the strength table (mobility) — entered sets
        // mean the exercise is done; per-set detail lives in the editor.
        if let sets = exercise.sets, !sets.isEmpty {
            return .done
        }
        if let actualReps = exercise.actualReps {
            return repsActual(for: exercise, actualReps: actualReps)
        }
        return .none
    }

    /// Entered reps ride along with the weight instead of being swallowed by it.
    private func weightActual(for exercise: ExerciseLogInput, weight: Double) -> ExerciseList.Actual {
        let kg = "\(weight.roundedWeightText) kg"
        let repsText = exercise.actualReps.flatMap(enteredRepsDisplay)
        return .weight(
            repsText.map { "\($0) · \(kg)" } ?? kg,
            rx: weight == exercise.plannedWeight
        )
    }

    private func repsActual(for exercise: ExerciseLogInput, actualReps: String) -> ExerciseList.Actual {
        // "12" done of a planned "30" → partial row (DNF cutoff point).
        if let done = EnteredValue.number(actualReps),
           let planned = exercise.plannedReps.flatMap(EnteredValue.number),
           done < planned {
            return .partial(done: done, total: planned)
        }
        // Show the entered number instead of a bare ✓.
        return enteredRepsDisplay(actualReps).map { .weight($0, rx: false) } ?? .done
    }

    /// Entered-value display: "54x" → "54 reps"; "20 cal" / "400m" / "21-15-9"
    /// stay as typed. Nil for empty strings (falls back to ✓/—).
    private func enteredRepsDisplay(_ raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return nil }
        guard let value = EnteredValue.number(trimmed) else { return trimmed }
        return EnteredValue.isPlainReps(trimmed) ? String(localized: "\(value) reps", bundle: .main) : trimmed
    }

    private func repPrefix(_ plannedReps: String?) -> String? {
        guard let plannedReps, !plannedReps.isEmpty else { return nil }
        return Int(plannedReps) != nil ? "\(plannedReps)×" : plannedReps
    }

    // MARK: - Helpers

    /// A single lift is named after the movement; a superset after the block.
    private var strengthHeaderName: String? {
        store.isMultiExerciseStrength ? store.result.name : store.result.exercises.first?.displayName
    }

    private var strengthPlanSub: String? {
        guard isStrength, !store.isMultiExerciseStrength,
              let plannedReps = store.result.exercises.first?.plannedReps else { return nil }
        return String(localized: "Plan: \(plannedReps)", bundle: .main)
    }

    // Per-movement plan and equipment live in the section titles of a superset.
    private var strengthHeaderSubtitle: String? {
        guard !store.isMultiExerciseStrength else { return nil }
        let equipment = store.result.exercises.first?.equipmentCaption
        let subtitle = [strengthPlanSub, equipment].compactMap { $0 }.joined(separator: " · ")
        return subtitle.isEmpty ? nil : subtitle
    }

    /// Format + timing chip. Tabata surfaces its round count instead of a cap.
    private var capText: String? {
        switch store.wodType {
        case .tabata:
            return store.rounds.map { String(localized: "Tabata · \($0) rounds", bundle: .main) } ?? "Tabata"
        case .amrap:
            return store.capMinutes.map { String(localized: "AMRAP \($0) min", bundle: .main) }
        case .emom:
            return store.capMinutes.map { String(localized: "EMOM \($0) min", bundle: .main) }
        case .forTime, .strength, .olympicWeightlifting:
            return store.capMinutes.map { String(localized: "\($0) min cap", bundle: .main) }
        // .intervals is a session-level timer, not a scored WOD — no chip.
        case .mobility, .intervals:
            return nil
        }
    }

    private var isStrength: Bool {
        store.wodType.isStrength
    }

    private var emptyHint: String? {
        switch store.wodType {
        case .strength, .olympicWeightlifting:
            let count = store.result.exercises.reduce(0) { $0 + ($1.sets?.count ?? 0) }
            return String(localized: "\(count) sets · reps + kg", bundle: .main)
        case .forTime:
            return "mm:ss"
        case .amrap:
            return store.scoreEntry == .totalPerMovement ? nil : String(localized: "rounds + reps", bundle: .main)
        case .emom, .tabata, .mobility, .intervals:
            return nil
        }
    }

    /// Heaviest loaded set across the block, with the movement it belongs to.
    ///
    /// Ties go to the first set, matching the row the set table highlights — `max(by:)`
    /// would keep the last and make the two disagree.
    private var heaviestSet: (weight: Double, reps: Int, exercise: ExerciseLogInput)? {
        let candidates = store.result.exercises.flatMap { exercise in
            (exercise.sets ?? []).compactMap { set in set.weight.map { (weight: $0, reps: set.reps, exercise: exercise) } }
        }
        guard let top = candidates.map(\.weight).max() else { return nil }
        return candidates.first { $0.weight == top }
    }

    /// "× reps" under the heaviest set; a set with no reps entered drops the count.
    private func heaviestSetDetail(_ top: (weight: Double, reps: Int, exercise: ExerciseLogInput)) -> String? {
        let reps = top.reps > 0 ? "× \(top.reps)" : nil
        guard store.isMultiExerciseStrength else { return reps }
        return [reps, top.exercise.displayName].compactMap { $0 }.joined(separator: " · ")
    }

    private func timeText(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

// MARK: - Previews (one per scenario, see PLANS/wyniki-treningu-scenariusze.md)

private func previewCard(_ state: WODScoringFeature.State) -> some View {
    ResultCardView(
        store: Store(initialState: state) { WODScoringFeature() },
        accent: SummaryTheme.mint
    )
}

/// Scenario 1
/// Push press, 5 sets of 3 at 60 kg
/// Card 1: editing. Card 2: entered with corrected reps
#Preview("S1 · Siła · Push Press 5×3 @ 60 kg (edycja / po Gotowe)") {
    func pushPress(reps: [Int]) -> WorkoutSessionResult {
        WorkoutSessionResult(
            name: "Push Press",
            description: "",
            exercises: [
                ExerciseLogInput(
                    exerciseType: .pushPress,
                    equipment: .barbell,
                    category: .strength,
                    plannedReps: "3-3-3-3-3",
                    sets: reps.map { SetEntry(reps: $0, weight: 60) }
                ),
            ]
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var card = WODScoringFeature.State(
                    wodIndex: 0,
                    result: pushPress(reps: [3, 3, 3, 3, 3]),
                    wodType: .strength
                )
                card.phase = .editing
                return card
            }())
            previewCard({
                var card = WODScoringFeature.State(
                    wodIndex: 1,
                    result: pushPress(reps: [3, 3, 3, 3, 2]),
                    wodType: .strength
                )
                card.result.scoreResult = .forLoad(weight: 60)
                card.phase = .entered
                return card
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 2
/// Handstand push-ups 5-5-5-5-5 (bodyweight)
/// Barbell shoulder press 5-5-5-5-5
/// Handstand push-ups, max reps
/// Card 1: editing. Card 2: entered (reps 5, 5, 4, 3, 3; press at 30 kg)
#Preview("S2 · Siła · Strict Press (edycja / po Gotowe)") {
    func strictPress(sets: [[SetEntry]], maxReps: String?) -> WorkoutSessionResult {
        WorkoutSessionResult(
            name: "Strict Press",
            description: "",
            exercises: [
                ExerciseLogInput(
                    exerciseType: .handstandPushUps,
                    category: .gymnastics,
                    plannedReps: "5-5-5-5-5",
                    sets: sets[0]
                ),
                ExerciseLogInput(
                    exerciseType: .shoulderPress,
                    equipment: .barbell,
                    category: .strength,
                    plannedReps: "5-5-5-5-5",
                    sets: sets[1]
                ),
                ExerciseLogInput(
                    exerciseType: .handstandPushUps,
                    category: .gymnastics,
                    maxEffortUnit: .reps,
                    actualReps: maxReps
                ),
            ]
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var card = WODScoringFeature.State(
                    wodIndex: 0,
                    result: strictPress(
                        sets: [(0..<5).map { _ in SetEntry(reps: 5) }, (0..<5).map { _ in SetEntry(reps: 5) }],
                        maxReps: nil
                    ),
                    wodType: .strength
                )
                card.phase = .editing
                return card
            }())
            previewCard({
                var card = WODScoringFeature.State(
                    wodIndex: 1,
                    result: strictPress(
                        sets: [
                            [5, 5, 4, 3, 3].map { SetEntry(reps: $0) },
                            (0..<5).map { _ in SetEntry(reps: 5, weight: 30) },
                        ],
                        maxReps: "12"
                    ),
                    wodType: .strength
                )
                card.result.scoreResult = .forLoad(weight: 30)
                card.phase = .entered
                return card
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 3
/// Deadlift 5-5-5-5-5-max
/// Card 1: editing. Card 2: entered
#Preview("S3 · Siła · Deadlift 5×5 i + (edycja / po Gotowe)") {
    func deadlift(reps: [Int], weight: Double?) -> WorkoutSessionResult {
        WorkoutSessionResult(
            name: "Deadlift",
            description: "",
            exercises: [
                ExerciseLogInput(
                    exerciseType: .deadlift,
                    equipment: .barbell,
                    category: .strength,
                    plannedReps: "5-5-5-5-5-max",
                    sets: reps.map { SetEntry(reps: $0, weight: weight) }
                ),
            ]
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var card = WODScoringFeature.State(
                    wodIndex: 0,
                    result: deadlift(reps: [5, 5, 5, 5, 5, 0], weight: nil),
                    wodType: .strength
                )
                card.phase = .editing
                return card
            }())
            previewCard({
                var card = WODScoringFeature.State(
                    wodIndex: 1,
                    result: deadlift(reps: [5, 5, 5, 5, 5, 8], weight: 100),
                    wodType: .strength
                )
                card.result.scoreResult = .forLoad(weight: 100)
                card.phase = .entered
                return card
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenariusz  6
/// 3 runds
/// 200 m run
/// 15 pull-upów
/// Scenario 4 (example, not from a board)
/// 5 sets, each: 40 s strict handstand push-ups, 20 s rest, 40 s barbell row, 20 s rest
/// Card 1: editing, reps start at 0. Card 2: entered with reps counted in each 40 s window
#Preview("S4 · Siła · serie 40 s, HSPU i barbell row, przykład (edycja / po Gotowe)") {
    func board(hspu: [Int], row: [Int], rowWeight: Double?) -> WorkoutSessionResult {
        WorkoutSessionResult(
            name: "Strength",
            description: "5 sets, 40 s work, 20 s rest",
            exercises: [
                ExerciseLogInput(
                    exerciseType: .handstandPushUps,
                    category: .gymnastics,
                    sets: hspu.map { SetEntry(reps: $0) }
                ),
                ExerciseLogInput(
                    exerciseType: .bentOverRow,
                    equipment: .barbell,
                    category: .strength,
                    sets: row.map { SetEntry(reps: $0, weight: rowWeight) }
                ),
            ]
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = WODScoringFeature.State(
                    wodIndex: 0,
                    result: board(hspu: [0, 0, 0, 0, 0], row: [0, 0, 0, 0, 0], rowWeight: nil),
                    wodType: .strength
                )
                state.phase = .editing
                return state
            }())
            previewCard({
                var state = WODScoringFeature.State(
                    wodIndex: 1,
                    result: board(hspu: [9, 8, 7, 6, 6], row: [14, 14, 13, 12, 12], rowWeight: 40),
                    wodType: .strength
                )
                state.result.scoreResult = .forLoad(weight: 40)
                state.phase = .entered
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 5 (example, not from a board)
/// Clean and jerk, 6 sets of 2 at 60 kg
/// Card 1: editing, reps and kg from the plan. Card 2: entered, weight rising to 65 kg
#Preview("S5 · Podnoszenie ciężarów · Clean and Jerk 6×2 @ 60 kg, przykład (edycja / po Gotowe)") {
    func board(weights: [Double]) -> WorkoutSessionResult {
        WorkoutSessionResult(
            name: "Clean and Jerk",
            description: "",
            exercises: [
                ExerciseLogInput(
                    exerciseType: .cleanAndJerk,
                    equipment: .barbell,
                    category: .olympicLifting,
                    plannedReps: "2-2-2-2-2-2",
                    sets: weights.map { SetEntry(reps: 2, weight: $0) }
                ),
            ]
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = WODScoringFeature.State(
                    wodIndex: 0,
                    result: board(weights: [60, 60, 60, 60, 60, 60]),
                    wodType: .olympicWeightlifting
                )
                state.phase = .editing
                return state
            }())
            previewCard({
                var state = WODScoringFeature.State(
                    wodIndex: 1,
                    result: board(weights: [60, 60, 65, 65, 65, 60]),
                    wodType: .olympicWeightlifting
                )
                state.result.scoreResult = .forLoad(weight: 65)
                state.phase = .entered
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 6
/// 3 rounds, no clock
/// 200 m run
/// 15 pull-ups
/// Card 1: editing, all as planned. Card 2: entered (run 200, 200, 150 m; pull-ups 15, 15, 12)
#Preview("S6 · Rundy · 3 × 200 m bieg + 15 pull-upów (edycja / po Gotowe)") {
    func board(runMeters: [Int], pullUps: [Int]) -> WorkoutSessionResult {
        WorkoutSessionResult(
            name: "WOD 2",
            description: "3 rundy",
            exercises: [
                ExerciseLogInput(
                    exerciseType: .running,
                    category: .cardio,
                    target: .meters(200),
                    plannedReps: "200",
                    sets: runMeters.map { SetEntry(reps: 0, meters: $0) }
                ),
                ExerciseLogInput(
                    exerciseType: .pullUps,
                    category: .gymnastics,
                    target: .reps(15),
                    plannedReps: "15",
                    sets: pullUps.map { SetEntry(reps: $0) }
                ),
            ]
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = WODScoringFeature.State(
                    wodIndex: 0,
                    result: board(runMeters: [200, 200, 200], pullUps: [15, 15, 15]),
                    wodType: .strength,
                    rounds: 3
                )
                state.phase = .editing
                return state
            }())
            previewCard({
                var state = WODScoringFeature.State(
                    wodIndex: 1,
                    result: board(runMeters: [200, 200, 150], pullUps: [15, 15, 12]),
                    wodType: .strength,
                    rounds: 3
                )
                state.result.scoreResult = .completed
                state.phase = .entered
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 7
/// EMOM 12 min, 12 rounds
/// 10 kettlebell snatch (24 kg), 20 sit-ups
/// 12 front squat (50 kg), 12 bent over row (50 kg)
/// Card 1: editing, totals prefilled from the plan. Card 2: entered (rows corrected to 132)
#Preview("S7 · EMOM · WOD 1 (KB snatch, sit-ups, front squat, bent over row)") {
    func card(index: Int, scoreResult: WodScoreResult, reps: [String]) -> WODScoringFeature.State {
        WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "WOD 1",
                description: "EMOM 12 min, 12 rund",
                scoreResult: scoreResult,
                exercises: [
                    ExerciseLogInput(exerciseType: .kettlebellSnatch, category: .strength, target: .reps(120), plannedReps: "120", plannedWeight: 24, actualWeight: 24, actualReps: reps[0]),
                    ExerciseLogInput(exerciseType: .sitUps, category: .gymnastics, target: .reps(240), plannedReps: "240", actualReps: reps[1]),
                    ExerciseLogInput(exerciseType: .frontSquat, category: .olympicLifting, target: .reps(144), plannedReps: "144", plannedWeight: 50, actualWeight: 50, actualReps: reps[2]),
                    ExerciseLogInput(exerciseType: .bentOverRow, category: .strength, target: .reps(144), plannedReps: "144", plannedWeight: 50, actualWeight: 50, actualReps: reps[3]),
                ]
            ),
            wodType: .emom,
            capMinutes: 12,
            rounds: 12
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = card(index: 0, scoreResult: .completed, reps: ["120", "240", "144", "144"])
                state.phase = .editing
                return state
            }())
            previewCard({
                var state = card(index: 1, scoreResult: .completed, reps: ["120", "240", "144", "132"])
                state.phase = .entered
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 8
/// EMOM, 4 rounds, a different movement every minute
/// 5 strict pull-ups
/// 10 shuttle runs
/// 3 x 15 press
/// Card 1: editing, totals prefilled from the plan. Card 2: entered with one total corrected
#Preview("S8 · EMOM · 5 pull-ups, 10 shuttle runs, 3 × 15 press (edycja / po Gotowe)") {
    func card(index: Int, reps: [String]) -> WODScoringFeature.State {
        WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "WOD",
                description: "EMOM 12 min, 4 rundy",
                scoreResult: .completed,
                exercises: [
                    ExerciseLogInput(exerciseType: .pullUps, category: .gymnastics, target: .reps(20), plannedReps: "20", actualReps: reps[0]),
                    ExerciseLogInput(unmatchedName: "Shuttle runs", category: .cardio, target: .reps(40), plannedReps: "40", actualReps: reps[1]),
                    ExerciseLogInput(exerciseType: .shoulderPress, category: .strength, plannedReps: "180", actualReps: reps[2]),
                ]
            ),
            wodType: .emom,
            capMinutes: 12,
            rounds: 4
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = card(index: 0, reps: ["20", "40", "180"])
                state.phase = .editing
                return state
            }())
            previewCard({
                var state = card(index: 1, reps: ["20", "40", "165"])
                state.phase = .entered
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 9 (example, not from a board)
/// Tabata, 8 rounds of 20 s work and 10 s rest
/// Air squats, no rep count on the board
/// Card 1: editing, field empty. Card 2: entered with the typed total
#Preview("S9 · Tabata · air squats bez liczby, przykład (edycja / po Gotowe)") {
    func card(index: Int, reps: String?) -> WODScoringFeature.State {
        WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "Tabata",
                description: "8×20s/10s",
                scoreResult: .completed,
                exercises: [
                    ExerciseLogInput(exerciseType: .airSquat, category: .gymnastics, actualReps: reps),
                ]
            ),
            wodType: .tabata,
            rounds: 8
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = card(index: 0, reps: nil)
                state.phase = .editing
                return state
            }())
            previewCard({
                var state = card(index: 1, reps: "142")
                state.phase = .entered
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 10 (example, not from a board)
/// For Time 21-15-9, no cap
/// Thrusters (43 kg) and burpees
/// Cards: completed 14:05, entered, not finished (1 round + 12), entered as not finished
#Preview("S10 · For Time · 21-15-9 bez limitu, przykład (edycja / po Gotowe)") {
    func card(index: Int, scoreResult: WodScoreResult) -> WODScoringFeature.State {
        WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "WOD",
                description: "FOR TIME",
                scoreResult: scoreResult,
                exercises: [
                    ExerciseLogInput(exerciseType: .thrusters, category: .olympicLifting, plannedReps: "45", plannedWeight: 43, actualReps: "45"),
                    ExerciseLogInput(exerciseType: .burpees, category: .mixed, plannedReps: "45", actualReps: "45"),
                ]
            ),
            wodType: .forTime,
            repScheme: [21, 15, 9]
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = card(index: 0, scoreResult: .completed)
                state.phase = .editing
                state.wodStatus = .completed
                state.draftMinutes = 14
                state.draftSeconds = 5
                return state
            }())
            previewCard({
                var state = card(index: 1, scoreResult: .forTime(time: 845))
                state.phase = .entered
                state.wodStatus = .completed
                return state
            }())
            previewCard({
                var state = card(index: 2, scoreResult: .completed)
                state.phase = .editing
                state.wodStatus = .notFinished
                state.dnfRounds = 1
                state.dnfExtraReps = 12
                state.result.exercises[0].actualReps = "33"
                state.result.exercises[1].actualReps = "21"
                return state
            }())
            previewCard({
                var state = card(index: 3, scoreResult: .amrap(rounds: 1, extraReps: 12))
                state.phase = .entered
                state.wodStatus = .notFinished
                state.dnfRounds = 1
                state.dnfExtraReps = 12
                state.result.exercises[0].actualReps = "33"
                state.result.exercises[1].actualReps = "21"
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 11
/// For Time, cap 15 min, ladder 15-12-9
/// Bar muscle-ups 15-12-9, burpees 45-36-27
/// Cards: completed 12:40, entered, not finished (2 rounds + 19), entered as not finished
#Preview("S11 · For Time · limit 15 min, ukończony (edycja / po Gotowe)") {
    func card(index: Int, scoreResult: WodScoreResult) -> WODScoringFeature.State {
        WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "WOD 1",
                description: "FOR TIME, cap 15 min",
                scoreResult: scoreResult,
                exercises: [
                    ExerciseLogInput(exerciseType: .barMuscleUps, category: .gymnastics, plannedReps: "36", actualReps: "36"),
                    ExerciseLogInput(exerciseType: .burpees, category: .mixed, plannedReps: "108", actualReps: "108"),
                ]
            ),
            wodType: .forTime,
            capMinutes: 15,
            repScheme: [15, 12, 9],
            movementLadders: [1: [45, 36, 27]]
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = card(index: 0, scoreResult: .completed)
                state.phase = .editing
                state.wodStatus = .completed
                state.draftMinutes = 12
                state.draftSeconds = 40
                return state
            }())
            previewCard({
                var state = card(index: 1, scoreResult: .forTime(time: 760))
                state.phase = .entered
                state.wodStatus = .completed
                return state
            }())
            previewCard({
                var state = card(index: 2, scoreResult: .completed)
                state.phase = .editing
                state.wodStatus = .notFinished
                state.dnfRounds = 2
                state.dnfExtraReps = 19
                state.result.exercises[0].actualReps = "36"
                state.result.exercises[1].actualReps = "91"
                return state
            }())
            previewCard({
                var state = card(index: 3, scoreResult: .amrap(rounds: 2, extraReps: 19))
                state.phase = .entered
                state.wodStatus = .notFinished
                state.dnfRounds = 2
                state.dnfExtraReps = 19
                state.result.exercises[0].actualReps = "36"
                state.result.exercises[1].actualReps = "91"
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 12 (example)
/// For Time, cap 10 min
/// 100 burpees
/// Card 1: not finished at 72. Card 2: completed, plan restored to 100
#Preview("S12 · For Time · 100 burpees, limit 10 min (niedokończony)") {
    func card(index: Int, status: WODScoringFeature.WodStatus) -> WODScoringFeature.State {
        var state = WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "WOD 1",
                description: "FOR TIME, cap 10 min",
                exercises: [
                    ExerciseLogInput(exerciseType: .burpees, category: .mixed, target: .reps(100), plannedReps: "100"),
                ]
            ),
            wodType: .forTime,
            capMinutes: 10
        )
        state.phase = .editing
        state.wodStatus = status
        return state
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = card(index: 0, status: .notFinished)
                state.dnfExtraReps = 72
                state.result.exercises[0].actualReps = "72"
                return state
            }())
            previewCard({
                var state = card(index: 1, status: .completed)
                state.result.exercises[0].actualReps = "100"
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 13 (example, not from a board)
/// For Time, cap 12 min, one round
/// 40 wall balls, 30 toes to bar, 20 burpees
/// Card 1: not finished, 18 toes to bar. Card 2: entered, 58 reps
#Preview("S13 · For Time · 40 wall balls, 30 T2B, 20 burpees, przykład (niedokończony)") {
    func card(index: Int, scoreResult: WodScoreResult) -> WODScoringFeature.State {
        var state = WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "WOD",
                description: "FOR TIME, cap 12 min",
                scoreResult: scoreResult,
                exercises: [
                    ExerciseLogInput(exerciseType: .wallBalls, category: .mixed, target: .reps(40), plannedReps: "40", actualReps: "40"),
                    ExerciseLogInput(exerciseType: .toesToBar, category: .gymnastics, target: .reps(30), plannedReps: "30", actualReps: "18"),
                    ExerciseLogInput(exerciseType: .burpees, category: .mixed, target: .reps(20), plannedReps: "20"),
                ]
            ),
            wodType: .forTime,
            capMinutes: 12
        )
        state.wodStatus = .notFinished
        state.dnfExtraReps = 58
        return state
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = card(index: 0, scoreResult: .completed)
                state.phase = .editing
                return state
            }())
            previewCard({
                var state = card(index: 1, scoreResult: .amrap(rounds: 0, extraReps: 58))
                state.phase = .entered
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 14
/// For Time, cap 15 min, ladder 15-12-9
/// Bar muscle-ups 15-12-9, burpees 45-36-27 (own ladder)
/// Card 1: not finished, 2 rounds + 19. Card 2: completed
#Preview("S14 · For Time · 15 BMU / 30 pull-up + 45 burpee (edycja / po Gotowe)") {
    func board() -> WorkoutSessionResult {
        WorkoutSessionResult(
            name: "WOD 1",
            description: "FOR TIME, cap 15 min",
            exercises: [
                ExerciseLogInput(exerciseType: .barMuscleUps, category: .gymnastics, plannedReps: "36"),
                ExerciseLogInput(exerciseType: .burpees, category: .mixed, plannedReps: "108"),
            ]
        )
    }
    func card(index: Int) -> WODScoringFeature.State {
        WODScoringFeature.State(
            wodIndex: index,
            result: board(),
            wodType: .forTime,
            capMinutes: 15,
            repScheme: [15, 12, 9],
            movementLadders: [1: [45, 36, 27]]
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = card(index: 0)
                state.phase = .editing
                state.wodStatus = .notFinished
                state.dnfRounds = 2
                state.dnfExtraReps = 19
                state.result.exercises[0].actualReps = "36"
                state.result.exercises[1].actualReps = "91"
                return state
            }())
            previewCard({
                var state = card(index: 1)
                state.phase = .editing
                state.wodStatus = .completed
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 15 (example, not from a board)
/// For Time, 8 stations, a 1 km run before each one
/// Ski erg 1000 m, sled push 50 m (152 kg), sled pull 50 m (103 kg), burpee broad jump 80 m
/// Row 1000 m, farmer carry 200 m (24 kg), sandbag carry 100 m (20 kg), wall balls 100 reps (6 kg)
/// Card 1: editing, as planned. Card 2: one row changed. Card 3: not finished on station 4
#Preview("S15 · For Time · bieg 1 km przed 8 stacjami, przykład (zgodnie z planem / zmiana / niedokończony)") {
    func station(_ type: ExerciseType, _ category: MovementCategory, reps: String, weight: Double? = nil) -> ExerciseLogInput {
        ExerciseLogInput(exerciseType: type, category: category, plannedReps: reps, plannedWeight: weight, actualWeight: weight, actualReps: reps)
    }
    func card(index: Int) -> WODScoringFeature.State {
        var state = WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "WOD",
                description: "FOR TIME",
                exercises: [
                    ExerciseLogInput(exerciseType: .running, category: .cardio, target: .meters(8000), plannedReps: "8000m", actualReps: "8000m"),
                    station(.skiErg, .cardio, reps: "1000m"),
                    station(.sledPush, .strength, reps: "50m", weight: 152),
                    station(.sledPull, .strength, reps: "50m", weight: 103),
                    station(.burpeeBroadJump, .mixed, reps: "80m"),
                    station(.rowing, .cardio, reps: "1000m"),
                    station(.farmersCarry, .strength, reps: "200m", weight: 24),
                    station(.sandbagCarry, .strength, reps: "100m", weight: 20),
                    station(.wallBalls, .mixed, reps: "100", weight: 6),
                ]
            ),
            wodType: .forTime,
            fitnessRun: FitnessRunPlan(runMeters: 1000)
        )
        state.phase = .editing
        return state
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard(card(index: 0))
            previewCard({
                var state = card(index: 1)
                state.result.exercises[2].actualWeight = 102
                state.editedExerciseIndex = 2
                return state
            }())
            previewCard({
                var state = card(index: 2)
                state.wodStatus = .notFinished
                state.dnfRounds = 3
                state.dnfExtraReps = 35
                state.result.exercises[0].actualReps = "4000m"
                state.result.exercises[4].actualReps = "35m"
                for index in 5...8 {
                    state.result.exercises[index].actualReps = nil
                    state.result.exercises[index].actualWeight = nil
                }
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 16 (example, not from a board)
/// AMRAP 10 min, open ladder 3-6-9-12 and so on
/// Deadlift (80 kg), box jumps
/// Card 1: editing, 4 rounds + 8 reps. Card 2: entered
#Preview("S16 · AMRAP · drabinka 3-6-9-12…, deadlift i box jumps, przykład (edycja / po Gotowe)") {
    func card(index: Int, scoreResult: WodScoreResult) -> WODScoringFeature.State {
        var state = WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "WOD 1",
                description: "AMRAP 10 min",
                scoreResult: scoreResult,
                exercises: [
                    ExerciseLogInput(exerciseType: .deadlift, category: .strength, plannedWeight: 80, actualWeight: 80, actualReps: "38"),
                    ExerciseLogInput(exerciseType: .boxJumps, category: .gymnastics, actualReps: "30"),
                ]
            ),
            wodType: .amrap,
            capMinutes: 10,
            openLadder: OpenLadderPlan(firstRung: 3, step: 3)
        )
        state.dnfRounds = 4
        state.dnfExtraReps = 8
        return state
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = card(index: 0, scoreResult: .completed)
                state.phase = .editing
                return state
            }())
            previewCard({
                var state = card(index: 1, scoreResult: .amrap(rounds: 4, extraReps: 8))
                state.phase = .entered
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 17
/// AMRAP 20 min
/// 8 box sled push, 10 reverse lunges
/// 12 strict leg raise to chest, 6 pogo burpee box jump
/// Card 1: editing, 6 rounds + 14 reps. Card 2: entered
#Preview("S17 · AMRAP · 8 sled push… (edycja / po Gotowe)") {
    func card(index: Int, scoreResult: WodScoreResult) -> WODScoringFeature.State {
        WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "WOD A",
                description: "AMRAP 20",
                scoreResult: scoreResult,
                exercises: [
                    ExerciseLogInput(exerciseType: .sledPush, category: .mixed, plannedReps: "8", actualReps: "56"),
                    ExerciseLogInput(exerciseType: .lunges, category: .gymnastics, plannedReps: "10", actualReps: "66"),
                    ExerciseLogInput(exerciseType: .legRaises, category: .gymnastics, plannedReps: "12", actualReps: "72"),
                    ExerciseLogInput(unmatchedName: "Pogo burpee box jump", category: .mixed, plannedReps: "6", actualReps: "36"),
                ]
            ),
            wodType: .amrap,
            capMinutes: 20
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = card(index: 0, scoreResult: .completed)
                state.phase = .editing
                state.dnfRounds = 6
                state.dnfExtraReps = 14
                return state
            }())
            previewCard({
                var state = card(index: 1, scoreResult: .amrap(rounds: 6, extraReps: 14))
                state.phase = .entered
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 18 (example, not from a board)
/// AMRAP 10 min, every movement is "max" in the same unit
/// Max calories row, max calories ski erg
/// Card 1: editing, fields empty. Card 2: entered with a total of 112 cal
#Preview("S18 · AMRAP · max cal row i ski erg, przykład (edycja / po Gotowe)") {
    func card(index: Int, scoreResult: WodScoreResult, row: String?, ski: String?) -> WODScoringFeature.State {
        WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "WOD",
                description: "AMRAP 10 min",
                scoreResult: scoreResult,
                exercises: [
                    ExerciseLogInput(exerciseType: .rowing, category: .cardio, maxEffortUnit: .calories, actualReps: row),
                    ExerciseLogInput(exerciseType: .skiErg, category: .cardio, maxEffortUnit: .calories, actualReps: ski),
                ]
            ),
            wodType: .amrap,
            capMinutes: 10
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = card(index: 0, scoreResult: .completed, row: nil, ski: nil)
                state.phase = .editing
                return state
            }())
            previewCard({
                var state = card(index: 1, scoreResult: .forReps(reps: 112), row: "62 cal", ski: "50 cal")
                state.phase = .entered
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 19 (example, not from a board)
/// Mobility, 3 sets of 10 reps
/// Card 1: editing, reps prefilled, no kg column. Card 2: done
#Preview("S19 · Mobilność · 3 serie po 10, przykład (edycja / po Gotowe)") {
    func card(index: Int, scoreResult: WodScoreResult) -> WODScoringFeature.State {
        WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "Mobility",
                description: "3 sets of 10",
                scoreResult: scoreResult,
                exercises: [
                    ExerciseLogInput(
                        unmatchedName: "Hip openers",
                        category: .mobility,
                        plannedReps: "10",
                        sets: (0..<3).map { _ in SetEntry(reps: 10) }
                    ),
                ]
            ),
            wodType: .mobility
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = card(index: 0, scoreResult: .completed)
                state.phase = .editing
                return state
            }())
            previewCard({
                var state = card(index: 1, scoreResult: .completed)
                state.phase = .entered
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 20 (example, not from a board)
/// Boxing, 5 rounds of 3 min with 1 min rest
/// Card 1: editing, nothing to enter. Card 2: done
#Preview("S20 · Rundy z odpoczynkiem · boks 5×3 min, przykład (edycja / po Gotowe)") {
    func card(index: Int, scoreResult: WodScoreResult) -> WODScoringFeature.State {
        WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "Boxing",
                description: "5 rounds of 3 min, 1 min rest",
                scoreResult: scoreResult,
                exercises: [
                    ExerciseLogInput(unmatchedName: "Boxing rounds", category: .cardio),
                ]
            ),
            wodType: .intervals
        )
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard({
                var state = card(index: 0, scoreResult: .completed)
                state.phase = .editing
                return state
            }())
            previewCard({
                var state = card(index: 1, scoreResult: .completed)
                state.phase = .entered
                return state
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

#Preview("Fazy · pusty / edycja") {
    ScrollView {
        VStack(spacing: 12) {
            previewCard(
                WODScoringFeature.State(
                    wodIndex: 0,
                    result: WorkoutSessionResult(
                        name: "WOD 1",
                        description: "FOR TIME",
                        exercises: [
                            ExerciseLogInput(exerciseType: .doubleUnders, category: .cardio, plannedReps: "50"),
                            ExerciseLogInput(exerciseType: .thrusters, category: .olympicLifting, plannedReps: "10", plannedWeight: 40),
                        ]
                    ),
                    wodType: .forTime,
                    capMinutes: 12
                )
            )
            previewCard(
                WODScoringFeature.State(
                    wodIndex: 1,
                    result: WorkoutSessionResult(
                        name: "Strength",
                        description: "5×2 Back Squat",
                        exercises: [
                            ExerciseLogInput(
                                exerciseType: .backSquat,
                                category: .strength,
                                plannedReps: "2-2-2-2-2",
                                sets: (0..<5).map { _ in SetEntry(reps: 2) }
                            ),
                        ]
                    ),
                    wodType: .strength
                )
            )
            previewCard({
                var card = WODScoringFeature.State(
                    wodIndex: 2,
                    result: WorkoutSessionResult(
                        name: "WOD 2",
                        description: "FOR TIME",
                        exercises: [
                            ExerciseLogInput(exerciseType: .burpees, category: .mixed, plannedReps: "35"),
                        ]
                    ),
                    wodType: .forTime,
                    capMinutes: 11
                )
                card.phase = .editing
                card.draftMinutes = 9
                return card
            }())
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

/// Scenario 21 (board: DU, bar complex, T2B, bar complex, T2B, bar complex, DU)
/// Card 1: before entering, Card 2: after Gotowe. Each complex is one row, its parts under the name
#Preview("S21 · Bar complex · jeden wiersz na kompleks, części pod nazwą") {
    func complex(reps: String, group: UUID) -> [ExerciseLogInput] {
        [ExerciseType.powerClean, .frontSquat, .pushPress, .thrusters].map {
            ExerciseLogInput(exerciseType: $0, category: $0.category, complexGroup: group, plannedReps: reps, plannedWeight: 40)
        }
    }
    func card(index: Int, phase: WODScoringFeature.CardPhase) -> WODScoringFeature.State {
        var state = WODScoringFeature.State(
            wodIndex: index,
            result: WorkoutSessionResult(
                name: "WOD 1",
                description: "FOR TIME",
                exercises: [ExerciseLogInput(exerciseType: .doubleUnders, category: .cardio, plannedReps: "100")]
                    + complex(reps: "7", group: UUID())
                    + [ExerciseLogInput(exerciseType: .toesToBar, category: .gymnastics, plannedReps: "25")]
                    + complex(reps: "7", group: UUID())
                    + [ExerciseLogInput(exerciseType: .toesToBar, category: .gymnastics, plannedReps: "25")]
                    + complex(reps: "7", group: UUID())
                    + [ExerciseLogInput(exerciseType: .doubleUnders, category: .cardio, plannedReps: "100")]
            ),
            wodType: .forTime,
            capMinutes: 16
        )
        state.phase = phase
        return state
    }
    return ScrollView {
        VStack(spacing: 12) {
            previewCard(card(index: 0, phase: .empty))
            previewCard(card(index: 1, phase: .entered))
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}
