//
//  PercentLadderBuilder.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import Foundation

/// Pure conversion of a block's prescribed percentages into kilograms from the athlete's records.
public enum PercentLadderBuilder {

    /// Smallest load step the result is rounded to, and the step the base moves by.
    public static let roundingStep = 2.5

    /// Base offered when the movement has no record: an empty barbell.
    public static let emptyBarKilograms = 20.0

    /// Whether the movement prescribes a percent of the record, in its sets or its load tiers.
    public static func hasPercentages(in exercise: ExerciseSession) -> Bool {
        (exercise.plannedSets ?? []).contains { ($0.percentOfMax ?? 0) > 0 }
            || (exercise.loadTiers ?? []).contains {
                $0.unit == .percentOfMax && (($0.men ?? 0) > 0 || ($0.women ?? 0) > 0)
            }
    }

    /// One ladder per movement of the block that prescribes percentages, in plan order.
    public static func ladders(for workout: WorkoutSessionNew, entries: [PREntry]) -> [PercentLadder] {
        workout.exercises.compactMap { exercise -> PercentLadder? in
            let prescriptions = prescriptions(of: exercise)
            guard !prescriptions.isEmpty else { return nil }
            let movement = PRCatalog.weightMovement(for: exercise.type)
            let record = movement.flatMap { record(for: $0, entries: entries) }
            let rows = prescriptions.enumerated().map { index, prescription in
                PercentLadderRow(
                    id: index,
                    setIndex: prescription.setIndex,
                    reps: prescription.reps,
                    percent: prescription.percent,
                    kilograms: record.map { kilograms(record: $0.kilograms, percent: prescription.percent) }
                )
            }
            return PercentLadder(
                id: exercise.id,
                exerciseName: exercise.displayName,
                recordKilograms: record?.kilograms,
                recordDate: record?.date,
                baseKilograms: record?.kilograms,
                rows: rows
            )
        }
    }

    /// The same ladder with every row counted from another weight.
    public static func rebased(_ ladder: PercentLadder, to baseKilograms: Double) -> PercentLadder {
        PercentLadder(
            id: ladder.id,
            exerciseName: ladder.exerciseName,
            recordKilograms: ladder.recordKilograms,
            recordDate: ladder.recordDate,
            baseKilograms: baseKilograms,
            rows: ladder.rows.map { row in
                PercentLadderRow(
                    id: row.id,
                    setIndex: row.setIndex,
                    reps: row.reps,
                    percent: row.percent,
                    kilograms: kilograms(record: baseKilograms, percent: row.percent)
                )
            }
        )
    }

    /// Percent of the record, rounded to the nearest loadable step.
    static func kilograms(record: Double, percent: Double) -> Double {
        (record * percent / 100 / roundingStep).rounded() * roundingStep
    }

    /// Percentages of one movement: its sets first, the load tiers when no set carries one.
    private static func prescriptions(
        of exercise: ExerciseSession
    ) -> [(setIndex: Int?, reps: Int?, percent: Double)] {
        let fromSets: [(setIndex: Int?, reps: Int?, percent: Double)] = (exercise.plannedSets ?? [])
            .enumerated()
            .compactMap { index, set in
                guard let percent = set.percentOfMax, percent > 0 else { return nil }
                return (index, set.isMaxEffort ? nil : set.reps, percent)
            }
        guard fromSets.isEmpty else { return fromSets }

        var percents: [Double] = []
        for tier in exercise.loadTiers ?? [] where tier.unit == .percentOfMax {
            for percent in [tier.men, tier.women].compactMap({ $0 }) where percent > 0 && !percents.contains(percent) {
                percents.append(percent)
            }
        }
        return percents.map { (nil, nil, $0) }
    }

    /// The athlete's best weight for a catalog movement and the day it was set.
    private static func record(for movement: PRMovement, entries: [PREntry]) -> (kilograms: Double, date: Date)? {
        guard
            let best = PRResolver.summary(for: movement, entries: entries).best,
            case let .weight(kilograms) = best.score,
            kilograms > 0
        else { return nil }
        return (kilograms, best.date)
    }
}
