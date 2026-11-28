//
//  ScannedBoardMapperApprovedUnitsTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba on 28/11/2026.
//

import Testing

@testable import SharedModels

/// Ladder units, ladder summaries, set-table block type and the rower heuristic for every unit family.
@Suite("Scanned board mapper unit families")
struct ScannedBoardMapperApprovedUnitsTests {

    // MARK: - Ladder unit

    @Test(
        "A ladder rung takes its unit from the movement target, even with target value 0",
        arguments: [
            ("Cal Row", ScannedTargetUnit.calories, SetUnit?.some(.calories)),
            ("Run", .meters, .some(.meters)),
            ("Plank", .seconds, .some(.seconds)),
            ("Thruster", .reps, nil),
            ("Run", .km, nil),
            ("Hold", .minutes, nil),
            ("Lap", .laps, nil),
        ]
    )
    func ladderRungUnit(name: String, targetUnit: ScannedTargetUnit, expected: SetUnit?) throws {
        let movement = ScannedMovement(name: name, targetValue: 0, targetUnit: targetUnit)
        let exercise = try ScannedBoardBuilders.exercise(movement, kind: .conditioning, format: .forTime, repScheme: [21, 15, 9])

        #expect(exercise.plannedSets?.map(\.reps) == [21, 15, 9])
        #expect(exercise.plannedSets?.allSatisfy { $0.unit == expected } == true)
    }

    // MARK: - Ladder summary

    @Test(
        "A ladder summary carries its unit unless it is reps",
        arguments: [
            (SetUnit.meters, [400.0, 800, 1200], "400-800-1200 m"),
            (.seconds, [60.0, 45, 30], "60-45-30 s"),
            (.calories, [15.0, 12, 9], "15-12-9 cal"),
            (.reps, [21.0, 15, 9], "21-15-9"),
        ]
    )
    func ladderSummarySuffix(unit: SetUnit, values: [Double], expected: String) throws {
        let movement = ScannedMovement(name: "Movement", sets: values.map { ScannedSet(value: $0, unit: unit) })
        let exercise = try ScannedBoardBuilders.exercise(movement)

        #expect(exercise.info == expected)
    }

    // MARK: - Block type

    @Test("A set table in metres or calories is set work", arguments: [SetUnit.meters, .calories])
    func metreAndCalorieSetsWriteSets(unit: SetUnit) throws {
        let sets = Array(repeating: ScannedSet(value: 10, unit: unit), count: 3)
        let workout = try ScannedBoardBuilders.workout(
            ScannedBoardBuilders.section(kind: .conditioning, movements: [ScannedMovement(name: "Movement", sets: sets)])
        )

        #expect(workout.type == .strength)
        #expect(workout.timeCap == nil)
    }

    // MARK: - Row heuristic

    @Test(
        "A calorie or distance row is the rower",
        arguments: ["cal row", "Cal Row", "500m row", "2 km row", "meter row", "km row", "row", "rowing", "20 cal row"]
    )
    func ergometerRows(rawName: String) {
        #expect(ExerciseType.matched(fromRawName: rawName) == .rowing)
    }

    @Test("Barbell rows stay bent-over rows", arguments: ["barbell row", "BB row"])
    func barbellRows(rawName: String) {
        #expect(ExerciseType.matched(fromRawName: rawName) == .bentOverRow)
    }

    @Test(
        "Rows with another implement are not the rower",
        arguments: ["DB row", "dumbbell row", "single dumbbell row", "inverted row", "ring row", "gorilla row", "seal row"]
    )
    func otherRows(rawName: String) {
        #expect(ExerciseType.matched(fromRawName: rawName) != .rowing)
    }
}
