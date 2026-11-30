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
            chipText: chipTitle,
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
        if !isStrength || isMultiExerciseStrength {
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
            enteredScoreLine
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
        CardActionButton(title: emptyActionTitle) {
            send(.startEditingTapped)
        }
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
                    value: store.capMinutes.map { "\($0):00" } ?? "—",
                    detail: String(localized: "· \(rounds) rounds + \(extraReps) reps", bundle: .main)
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
                if isMultiExerciseStrength {
                    strengthSectionTitle(exercise)
                }
                SetTable(
                    sets: sets,
                    isEditing: false,
                    accent: accent,
                    isPR: exercise.isPR,
                    onReps: { _, _ in },
                    onWeight: { _, _ in }
                )
            }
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

    private var chipTitle: String {
        isStrength ? String(localized: "Strength", bundle: .main) : store.result.name
    }

    /// A single lift is named after the movement; a superset after the block.
    private var strengthHeaderName: String? {
        isMultiExerciseStrength ? store.result.name : store.result.exercises.first?.displayName
    }

    private var isMultiExerciseStrength: Bool {
        isStrength && store.result.exercises.count > 1
    }

    private var strengthPlanSub: String? {
        guard isStrength, !isMultiExerciseStrength,
              let plannedReps = store.result.exercises.first?.plannedReps else { return nil }
        return String(localized: "Plan: \(plannedReps)", bundle: .main)
    }

    // Per-movement plan and equipment live in the section titles of a superset.
    private var strengthHeaderSubtitle: String? {
        guard !isMultiExerciseStrength else { return nil }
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

    private var emptyActionTitle: String {
        isStrength ? String(localized: "Enter sets", bundle: .main) : String(localized: "Enter results", bundle: .main)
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
        guard isMultiExerciseStrength else { return reps }
        return [reps, top.exercise.displayName].compactMap { $0 }.joined(separator: " · ")
    }

    private func timeText(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

// MARK: - Previews (karty typów T1–T7 z makiety)

private func previewCard(_ state: WODScoringFeature.State) -> some View {
    ResultCardView(
        store: Store(initialState: state) { WODScoringFeature() },
        accent: SummaryTheme.mint
    )
}

#Preview("T1–T3 · For Time (cap ukończony / DNF / bez capa)") {
    ScrollView {
        VStack(spacing: 12) {
            previewCard(
                WODScoringFeature.State(
                    wodIndex: 0,
                    result: WorkoutSessionResult(
                        name: "WOD",
                        description: "FOR TIME",
                        scoreResult: .forTime(time: 540),
                        exercises: [
                            ExerciseLogInput(exerciseType: .doubleUnders, category: .cardio, plannedReps: "50", actualReps: "50"),
                            ExerciseLogInput(exerciseType: .shoulderPress, category: .strength, plannedReps: "5", plannedWeight: 40, actualWeight: 40),
                        ]
                    ),
                    wodType: .forTime,
                    capMinutes: 11
                )
            )
            previewCard(
                WODScoringFeature.State(
                    wodIndex: 1,
                    result: WorkoutSessionResult(
                        name: "WOD",
                        description: "FOR TIME",
                        scoreResult: .amrap(rounds: 4, extraReps: 12),
                        exercises: [
                            ExerciseLogInput(exerciseType: .thrusters, category: .olympicLifting, plannedReps: "30", plannedWeight: 40, actualReps: "12"),
                            ExerciseLogInput(exerciseType: .burpees, category: .mixed, plannedReps: "35"),
                        ]
                    ),
                    wodType: .forTime,
                    capMinutes: 11
                )
            )
            previewCard(
                WODScoringFeature.State(
                    wodIndex: 2,
                    result: WorkoutSessionResult(
                        name: "WOD",
                        description: "FOR TIME",
                        scoreResult: .forTime(time: 872),
                        exercises: [
                            ExerciseLogInput(exerciseType: .thrusters, category: .olympicLifting, plannedReps: "21-15-9", actualReps: "21-15-9"),
                        ]
                    ),
                    wodType: .forTime
                )
            )
        }
        .padding(16)
    }
    .background(SummaryTheme.background)
}

#Preview("T4–T7 · AMRAP / EMOM / Tabata / Strength") {
    ScrollView {
        VStack(spacing: 12) {
            previewCard(
                WODScoringFeature.State(
                    wodIndex: 0,
                    result: WorkoutSessionResult(
                        name: "WOD",
                        description: "AMRAP 20",
                        scoreResult: .amrap(rounds: 6, extraReps: 14),
                        exercises: [
                            ExerciseLogInput(exerciseType: .pullUps, category: .gymnastics, plannedReps: "9", actualReps: "9"),
                            ExerciseLogInput(exerciseType: .thrusters, category: .olympicLifting, plannedReps: "8", plannedWeight: 50, actualWeight: 50),
                        ]
                    ),
                    wodType: .amrap,
                    capMinutes: 20
                )
            )
            previewCard({
                var card = WODScoringFeature.State(
                    wodIndex: 1,
                    result: WorkoutSessionResult(
                        name: "EMOM 12",
                        description: "EMOM",
                        scoreResult: .completed,
                        note: "od 9. minuty row po 10 cal.",
                        exercises: [
                            ExerciseLogInput(exerciseType: .rowing, category: .cardio, plannedReps: "12 cal", actualReps: "12"),
                            ExerciseLogInput(exerciseType: .burpees, category: .mixed, plannedReps: "10", actualReps: "10"),
                        ]
                    ),
                    wodType: .emom
                )
                card.phase = .entered
                return card
            }())
            previewCard({
                var card = WODScoringFeature.State(
                    wodIndex: 2,
                    result: WorkoutSessionResult(
                        name: "Tabata",
                        description: "8×20s/10s",
                        scoreResult: .completed,
                        exercises: [
                            ExerciseLogInput(exerciseType: .airSquat, category: .gymnastics, plannedReps: "8x20s", actualReps: "done"),
                        ]
                    ),
                    wodType: .tabata
                )
                card.phase = .entered
                return card
            }())
            previewCard(
                WODScoringFeature.State(
                    wodIndex: 3,
                    result: WorkoutSessionResult(
                        name: "Strength",
                        description: "5×2 Back Squat",
                        scoreResult: .forLoad(weight: 150),
                        exercises: [
                            ExerciseLogInput(
                                exerciseType: .backSquat,
                                category: .strength,
                                plannedReps: "2-2-2",
                                sets: [
                                    SetEntry(reps: 2, weight: 145),
                                    SetEntry(reps: 2, weight: 150),
                                    SetEntry(reps: 2, weight: 147),
                                ],
                                isPR: true
                            ),
                        ]
                    ),
                    wodType: .strength
                )
            )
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
