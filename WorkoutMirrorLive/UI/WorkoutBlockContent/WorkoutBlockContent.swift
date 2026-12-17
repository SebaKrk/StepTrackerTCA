//
//  WorkoutBlockContent.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import SharedModels
import SwiftUI

/// A block's format row, movements and notes, shared by the plan screens and the live workout.
struct WorkoutBlockContent: View {

    // MARK: - Properties

    /// The block being shown.
    let workout: WorkoutSessionNew

    /// Movements with an open scan finding; empty everywhere but the scan preview.
    var flaggedExerciseIds: Set<UUID> = []

    /// Applied kilogram conversions by exercise id; empty everywhere but the live workout.
    var appliedLadders: [UUID: PercentLadder] = [:]

    /// Opens the kilogram conversion of the block; nil hides the button.
    var onConvertTapped: (() -> Void)? = nil

    // MARK: - Body

    var body: some View {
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
                    Text(tiersDescription(tiers) + appliedSummary(exercise, type: type, separator: " · "))
                        .font(.caption)
                        .foregroundStyle(.blue)
                } else if let weight = exercise.weight {
                    Text(weightDescription(weight))
                        .font(.caption)
                        .foregroundStyle(.blue)
                } else if !appliedSummary(exercise, type: type, separator: "").isEmpty {
                    Text(appliedSummary(exercise, type: type, separator: ""))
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
                    plannedSetsList(sets, ladder: appliedLadders[exercise.id])
                }

                if let onConvertTapped, PercentLadderBuilder.hasPercentages(in: exercise) {
                    convertButton(appliedLadders[exercise.id], action: onConvertTapped)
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

    /// The sets as a table, so counts and loads line up in their own columns.
    private func plannedSetsList(_ sets: [PlannedSet], ladder: PercentLadder?) -> some View {
        Grid(alignment: .trailing, horizontalSpacing: 10, verticalSpacing: 1) {
            ForEach(Array(sets.enumerated()), id: \.offset) { index, set in
                plannedSetRow(
                    number: index + 1,
                    set: set,
                    appliedKilograms: ladder?.rows.first { $0.setIndex == index }?.kilograms
                )
            }
        }
        .font(.caption)
        .monospacedDigit()
        .padding(.top, 1)
    }

    /// One set: its label, its count, its load and the kilograms applied from the record.
    private func plannedSetRow(number: Int, set: PlannedSet, appliedKilograms: Double?) -> some View {
        GridRow {
            Text(setLabel(number))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(setCount(set))
                .foregroundStyle(.primary)
            if let load = setLoad(set) {
                Text(load)
                    .foregroundStyle(.blue)
            }
            if let appliedKilograms {
                Text("\(formatLoad(appliedKilograms)) kg")
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
            }
        }
    }

    /// Opens the conversion; once applied it names the record the kilograms come from.
    private func convertButton(_ ladder: PercentLadder?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(convertTitle(ladder))
                Image(systemName: "chevron.right")
            }
            .font(.caption)
            .foregroundStyle(.blue)
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.top, 2)
    }

    private func convertTitle(_ ladder: PercentLadder?) -> String {
        guard let base = ladder?.baseKilograms else {
            return String(localized: "Convert to kg")
        }
        return base == ladder?.recordKilograms
            ? String(localized: "From your record of \(formatLoad(base)) kg")
            : String(localized: "Counted from \(formatLoad(base)) kg")
    }

    /// "52.5 kg" for applied kilograms that no set row shows; empty when there are none.
    private func appliedSummary(_ exercise: ExerciseSession, type: ExerciseWorkoutType, separator: String) -> String {
        let showsSetRows = type.showsPerSetRows && !(exercise.plannedSets ?? []).isEmpty
        var kilograms: [Double] = []
        for row in appliedLadders[exercise.id]?.rows ?? [] where !showsSetRows || row.setIndex == nil {
            if let value = row.kilograms, !kilograms.contains(value) {
                kilograms.append(value)
            }
        }
        guard !kilograms.isEmpty else { return "" }
        return separator + kilograms.map(formatLoad).joined(separator: " / ") + " kg"
    }

    private func setLabel(_ number: Int) -> String {
        String(localized: "Set \(number)")
    }

    /// "5×" before a load, "5" or "12 cal" when the set has none.
    private func setCount(_ set: PlannedSet) -> String {
        let count = set.isMaxEffort ? String(localized: "max") : "\(set.reps)"
        let unit = set.unit.flatMap(setUnitSuffix).map { " \($0)" } ?? ""
        let hasLoad = set.suggestedWeight != nil || set.percentOfMax != nil
        guard hasLoad, !set.isMaxEffort, unit.isEmpty else { return count + unit }
        return "\(count)×"
    }

    /// "60 kg" or "70%"; nil when the plan gives the set no load.
    private func setLoad(_ set: PlannedSet) -> String? {
        if let kg = set.suggestedWeight {
            return "\(formatLoad(kg)) kg"
        }
        if let percent = set.percentOfMax {
            return "\(formatLoad(percent))%"
        }
        return nil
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

    // MARK: - Helpers

    private func targetParts(_ target: ExerciseTarget) -> (value: String, unit: String) {
        switch target {
        case .reps(let n):     return ("\(n)", String(localized: "reps", bundle: .main))
        case .calories(let n): return ("\(n)", "cal")
        case .meters(let n):   return ("\(n)", "m")
        case .seconds(let n):  return ("\(n)", "sec")
        case .minutes(let n):  return ("\(n)", "min")
        case .rounds(let n):   return ("\(n)", String(localized: "rounds", bundle: .main))
        case .laps(let n):     return ("\(n)", String(localized: "laps", bundle: .main))
        }
    }

    private func weightDescription(_ weight: WeightConfiguration) -> String {
        var parts: [String] = []
        if let men = weight.men { parts.append("M: \(men.formatted(.number.precision(.fractionLength(0...1)))) kg") }
        if let women = weight.women { parts.append("W: \(women.formatted(.number.precision(.fractionLength(0...1)))) kg") }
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
