//
//  WorkoutDetailContent.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 12/02/2026.
//
//  Shared workout detail UI used by both WorkoutPreviewView and PlanDetailView.

import SharedModels
import SwiftUI

/// Displays a full TrainingSession — summary card, warmup, WODs, cooldown.
///
/// Both WorkoutPreviewView (scan flow) and PlanDetailView (plans list) use this
/// component. The warmup/cooldown sections are collapsible via bindings.
struct WorkoutDetailContent: View {

    let session: TrainingSession
    let isWarmupExpanded: Binding<Bool>
    let isCooldownExpanded: Binding<Bool>
    /// Open scan findings per block id; empty everywhere but the scan preview.
    var blockFlagCounts: [UUID: Int] = [:]
    /// Movements with an open scan finding; empty everywhere but the scan preview.
    var flaggedExerciseIds: Set<UUID> = []

    var body: some View {
        VStack(spacing: 12) {
            summaryCard

            if let warmUp = session.warmUp {
                warmupCard(warmUp)
            }

            ForEach(session.workouts) { workout in
                wodCard(workout)
            }

            if let coolDown = session.coolDown {
                cooldownCard(coolDown)
            }
        }
    }

    // MARK: - Summary Card

    private var summaryCard: some View {
        GroupBox {
            VStack(spacing: 12) {
                HStack(spacing: 0) {
                    statColumn(title: String(localized: "Duration", bundle: .main), value: formatDuration(), alignment: .leading)
                        .frame(maxWidth: 110)
                    statColumn(title: String(localized: "Location", bundle: .main), value: session.location.title)
                        .frame(maxWidth: 90)
                    statColumn(title: String(localized: "Type", bundle: .main), value: formatTypes(), isLast: true)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(4)
        } label: {
            VStack {
                sessionHeader
                Divider()
            }
        }
        .styledGroupBox()
    }

    private var sessionHeader: some View {
        HStack {
            Image(systemName: session.activity.iconName.replacingOccurrences(of: ".circle.fill", with: ""))
                .resizable()
                .scaledToFit()
                .foregroundColor(.primary)
                .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(session.title)
                    .foregroundColor(.primary)
                    .font(.title2)
                    .bold()
                Text(session.date, style: .date)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }

    // MARK: - Warmup Card

    private func warmupCard(_ warmUp: WarmUpSession) -> some View {
        GroupBox {
            DisclosureGroup(isExpanded: isWarmupExpanded) {
                sideSectionContent(
                    description: warmUp.description,
                    block: warmUp.block,
                    order: warmUp.resolvedOrder
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 4)
            } label: {
                HStack {
                    Text("Warmup")
                        .font(.headline)
                        .foregroundColor(.primary)
                    Spacer()
                    if let time = warmUp.time {
                        Text("\(time) min")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .styledGroupBox()
    }

    // MARK: - WOD Card

    private func wodCard(_ workout: WorkoutSessionNew) -> some View {
        GroupBox {
            blockContent(workout)
            .padding(4)
        } label: {
            VStack {
                HStack {
                    Text(workout.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Spacer()
                    if let count = blockFlagCounts[workout.id], count > 0 {
                        flagBadge(count)
                    }
                }
                Divider()
            }
        }
        .styledGroupBox()
    }

    // MARK: - Side Section Content

    /// Warm-up or cool-down body: notes and block in the order the plan chose.
    private func sideSectionContent(
        description: String,
        block: WorkoutSessionNew?,
        order: SideBlockOrder
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if order == .blockFirst {
                sideBlock(block)
                if block != nil && !description.isEmpty { Divider() }
                sideNotes(description)
            } else {
                sideNotes(description)
                if block != nil && !description.isEmpty { Divider() }
                sideBlock(block)
            }
        }
    }

    @ViewBuilder
    private func sideNotes(_ description: String) -> some View {
        if !description.isEmpty {
            Text(description)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private func sideBlock(_ block: WorkoutSessionNew?) -> some View {
        if let block {
            blockContent(block)
        }
    }

    // MARK: - Block Content

    /// A block's format row, movements and notes; shared by workout cards and the warm-up and cool-down block.
    private func blockContent(_ workout: WorkoutSessionNew) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(workout.type.displayName.uppercased())
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(workout.type.color.opacity(0.8))
                    .cornerRadius(6)

                if let timeCap = workout.timeCap {
                    Text("\(timeCap) min")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let ladder = workout.repScheme, !ladder.isEmpty {
                    Label(ladderDescription(ladder), systemImage: "arrow.clockwise")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else if let fitnessRun = workout.fitnessRun {
                    fitnessRunLabel(fitnessRun)
                } else if let openLadder = workout.openLadder {
                    openLadderLabel(openLadder)
                } else if let rounds = workout.rounds {
                    Label("\(rounds) rounds", systemImage: "arrow.clockwise")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let everySeconds = workout.everySeconds {
                    Label(cadenceDescription(everySeconds), systemImage: "timer")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            if let fitnessRun = workout.fitnessRun {
                ForEach(Array(workout.exercises.enumerated()), id: \.element.id) { index, exercise in
                    exerciseRow(exercise, type: workout.type, stationNumber: index + 1)
                }
                fitnessRunTotals(fitnessRun, stationCount: workout.exercises.count)
            } else {
                ForEach(workout.exercises) { exercise in
                    exerciseRow(exercise, type: workout.type)
                }
            }

            if let notes = workout.notes, !notes.isEmpty {
                workoutNotes(notes)
            }
        }
    }

    // MARK: - Open Ladder

    private func openLadderLabel(_ openLadder: OpenLadderPlan) -> some View {
        Text(verbatim: openLadder.summary)
            .font(.caption)
            .foregroundStyle(.secondary)
    }

    // MARK: - Fitness Run

    private func fitnessRunLabel(_ fitnessRun: FitnessRunPlan) -> some View {
        Text(verbatim: "Fitness Run · \(fitnessRun.runMeters) m")
            .font(.caption)
            .foregroundStyle(.secondary)
    }

    private func fitnessRunTotals(_ fitnessRun: FitnessRunPlan, stationCount: Int) -> some View {
        Text("Stations: \(stationCount) · run in total: \(fitnessRun.totalRunMeters(stationCount: stationCount)) m")
            .font(.caption)
            .foregroundStyle(.secondary)
    }

    private func stationNumberLabel(_ number: Int) -> some View {
        Text("\(number)")
            .font(.caption)
            .fontWeight(.semibold)
            .monospacedDigit()
            .foregroundStyle(.secondary)
            .frame(width: 16, alignment: .leading)
            .padding(.top, 2)
    }

    private func flagBadge(_ count: Int) -> some View {
        Label("\(count)", systemImage: "exclamationmark.triangle.fill")
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundStyle(.orange)
    }

    // MARK: - Exercise Row

    private func exerciseRow(
        _ exercise: ExerciseSession,
        type: ExerciseWorkoutType,
        stationNumber: Int? = nil
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            if let stationNumber {
                stationNumberLabel(stationNumber)
            } else {
                Circle()
                    .fill(Color.blue.opacity(0.3))
                    .frame(width: 8, height: 8)
                    .padding(.top, 6)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(exercise.displayName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)

                    if flaggedExerciseIds.contains(exercise.id) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }

                    if let segment = exercise.segment {
                        segmentBadge(segment)
                    }

                    Spacer()

                    if let target = exercise.target {
                        targetLabel(target, perSide: exercise.perSide)
                    } else if exercise.isMaxEffort {
                        maxEffortLabel(for: exercise)
                    }
                }

                if let partsLine = exercise.complexPartsLine {
                    Text(partsLine)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let tiers = exercise.loadTiers, !tiers.isEmpty {
                    Text(tiersDescription(tiers))
                        .font(.caption)
                        .foregroundStyle(.blue)
                } else if let weight = exercise.weight {
                    Text(weightDescription(weight))
                        .font(.caption)
                        .foregroundStyle(.blue)
                }

                if exercise.type.supportsEquipmentSelection {
                    if let equipment = exercise.effectiveEquipment {
                        Label {
                            Text(equipment.displayName)
                        } icon: {
                            EquipmentSymbolImage(name: equipment.symbolName)
                        }
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else if exercise.equipmentSelection == .some(.none) {
                        Label("No equipment", systemImage: "figure")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                if type.showsPerSetRows, let sets = exercise.plannedSets, !sets.isEmpty {
                    plannedSetsList(sets)
                }

                if let note = exerciseNote(exercise, type: type) {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    // MARK: - Planned Sets

    private func plannedSetsList(_ sets: [PlannedSet]) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            ForEach(Array(sets.enumerated()), id: \.offset) { index, set in
                plannedSetRow(number: index + 1, set: set)
            }
        }
        .padding(.top, 1)
    }

    private func plannedSetRow(number: Int, set: PlannedSet) -> some View {
        HStack(spacing: 6) {
            Text(setLabel(number))
                .foregroundStyle(.secondary)
            Spacer(minLength: 8)
            Text(setValue(set))
                .foregroundColor(.primary)
        }
        .font(.caption)
        .monospacedDigit()
    }

    private func setLabel(_ number: Int) -> String {
        String(localized: "Set \(number)")
    }

    private func setValue(_ set: PlannedSet) -> String {
        let count = set.isMaxEffort ? String(localized: "max") : "\(set.reps)"
        let unit = set.unit.flatMap(setUnitSuffix).map { " \($0)" } ?? ""
        if let kg = set.suggestedWeight {
            return "\(count)\(unit) × \(kg.formatted(.number.precision(.fractionLength(0...1)))) kg"
        }
        if let percent = set.percentOfMax {
            return "\(count)\(unit) @ \(percent.formatted(.number.precision(.fractionLength(0...1))))%"
        }
        return "\(count)\(unit)"
    }

    private func setUnitSuffix(_ unit: SetUnit) -> String? {
        switch unit {
        case .reps: return nil
        case .seconds: return "s"
        case .meters: return "m"
        case .calories: return "cal"
        }
    }

    // The set scheme ("3×15") is the first line of `info` and is shown as explicit
    // rows above, so only the remaining note (cue/scaling) renders here. A WOD
    // prints no rows, so its whole note survives.
    private func exerciseNote(_ exercise: ExerciseSession, type: ExerciseWorkoutType) -> String? {
        guard let info = exercise.info else { return nil }
        guard type.showsPerSetRows, let sets = exercise.plannedSets, !sets.isEmpty else { return info }
        let remainder = info
            .split(separator: "\n", omittingEmptySubsequences: false)
            .dropFirst()
            .joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return remainder.isEmpty ? nil : remainder
    }

    // MARK: - Cooldown Card

    private func cooldownCard(_ coolDown: CoolDownSession) -> some View {
        GroupBox {
            DisclosureGroup(isExpanded: isCooldownExpanded) {
                sideSectionContent(
                    description: coolDown.description,
                    block: coolDown.block,
                    order: coolDown.resolvedOrder
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 4)
            } label: {
                HStack {
                    Text("Cooldown")
                        .font(.headline)
                        .foregroundColor(.primary)
                    Spacer()
                    if let time = coolDown.time {
                        Text("\(time) min")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .styledGroupBox()
    }

    // MARK: - Stat Column

    private func statColumn(
        title: String,
        value: String,
        alignment: HorizontalAlignment = .center,
        isLast: Bool = false
    ) -> some View {
        HStack(spacing: 0) {
            VStack(alignment: alignment, spacing: 4) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .bold()
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))

            if !isLast {
                Divider()
                    .frame(height: 36)
            }
        }
    }

    // MARK: - Helpers

    private func formatDuration() -> String {
        let total = session.plannedTotalMinutes
        return total > 0 ? "~\(total) min" : "–"
    }

    private func formatTypes() -> String {
        let types = Array(Set(session.workouts.map { $0.type.displayName }))
        return types.isEmpty ? "–" : types.joined(separator: " · ")
    }

    private func targetParts(_ target: ExerciseTarget) -> (value: String, unit: String) {
        switch target {
        case .reps(let n):     return ("\(n)", "reps")
        case .calories(let n): return ("\(n)", "cal")
        case .meters(let n):   return ("\(n)", "m")
        case .seconds(let n):  return ("\(n)", "sec")
        case .minutes(let n):  return ("\(n)", "min")
        case .rounds(let n):   return ("\(n)", "rounds")
        case .laps(let n):     return ("\(n)", "laps")
        }
    }

    private func weightDescription(_ weight: WeightConfiguration) -> String {
        var parts: [String] = []
        if let men = weight.men { parts.append("M: \(men) kg") }
        if let women = weight.women { parts.append("W: \(women) kg") }
        return parts.joined(separator: " / ")
    }

    // MARK: - Schema v2 fields

    private func workoutNotes(_ notes: String) -> some View {
        Text(notes)
            .font(.caption)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func targetLabel(_ target: ExerciseTarget, perSide: Bool) -> some View {
        let (value, unit) = targetParts(target)
        return HStack(spacing: 2) {
            Text(value)
                .font(.subheadline)
                .foregroundColor(.primary)
            Text(perSide ? String(localized: "\(unit)/side") : unit)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    /// The "max" tag of an exercise row, with the unit when it counts one.
    private func maxEffortLabel(for exercise: ExerciseSession) -> some View {
        Text(maxEffortText(for: exercise))
            .font(.subheadline)
            .foregroundStyle(.secondary)
    }

    /// "max", with the unit it counts when that is not reps: "max cal", "max m".
    private func maxEffortText(for exercise: ExerciseSession) -> String {
        switch exercise.maxEffortCountUnit {
        case .calories: String(localized: "max cal")
        case .meters: String(localized: "max m")
        case .seconds: String(localized: "max s")
        case .reps, nil: String(localized: "max")
        }
    }

    private func segmentBadge(_ segment: MovementSegment) -> some View {
        Text(segmentTitle(segment))
            .font(.caption2)
            .fontWeight(.semibold)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color.secondary.opacity(0.15))
            .cornerRadius(4)
    }

    private func segmentTitle(_ segment: MovementSegment) -> String {
        switch segment {
        case .buyIn: return String(localized: "Buy-in")
        case .round: return String(localized: "Round")
        case .cashOut: return String(localized: "Cash-out")
        }
    }

    private func cadenceDescription(_ everySeconds: Int) -> String {
        everySeconds % 60 == 0
            ? String(localized: "every \(everySeconds / 60) min")
            : String(localized: "every \(everySeconds) s")
    }

    /// "Rx 24/16 kg · Rx+ 28/20 kg · Pro 32/24 kg"; a single load is just "22.5 kg".
    private func tiersDescription(_ tiers: [LoadTier]) -> String {
        tiers.map { tier in
            let men = tier.men.map(formatLoad)
            let women = tier.women.map(formatLoad)
            let pair: String
            switch (men, women) {
            case let (m?, w?) where m != w: pair = "\(m)/\(w)"
            case let (m?, _): pair = m
            case let (nil, w?): pair = w
            case (nil, nil): pair = "–"
            }
            let unit: String = switch tier.unit {
            case .percentOfMax: "%"
            case .percentOfBodyWeight: String(localized: "% of body weight")
            case .kg, .lb, .pood: " \(tier.unit.rawValue)"
            }
            let name = tierTitle(tier.tier)
            return name.isEmpty ? pair + unit : "\(name) \(pair)\(unit)"
        }
        .joined(separator: " · ")
    }

    private func tierTitle(_ tier: LoadTier.Tier) -> String {
        switch tier {
        case .single: return ""
        case .rx: return "Rx"
        case .rxPlus: return "Rx+"
        case .pro: return "Pro"
        case .scaled: return String(localized: "Scaled")
        }
    }

    private func formatLoad(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)))
    }

    /// "10→1 · 55" for an unbroken run of rungs; "21-15-9 · 45" when the ladder skips.
    private func ladderDescription(_ ladder: [Int]) -> String {
        let total = ladder.reduce(0, +)
        let isRun = ladder.count > 3 && zip(ladder, ladder.dropFirst()).allSatisfy { $0 - $1 == 1 }
        let scheme = isRun
            ? "\(ladder[0])→\(ladder[ladder.count - 1])"
            : ladder.map(String.init).joined(separator: "-")
        return "\(scheme) · \(total)"
    }

}
