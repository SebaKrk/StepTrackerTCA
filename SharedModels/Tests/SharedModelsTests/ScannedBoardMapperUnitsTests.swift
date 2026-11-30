//
//  ScannedBoardMapperUnitsTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba on 28/11/2026.
//

import Testing

@testable import SharedModels

/// Golden tests: a calorie, distance or time number on the board must stay in its unit all the way into the plan.
@Suite("Scanned board mapper units")
struct ScannedBoardMapperUnitsTests {

    // MARK: - Ladders

    @Test("A 21-15-9 ladder keeps the thruster in reps with its load and writes the Cal Row in calories")
    func ladderMixesRepsAndCalories() throws {
        let thruster = ScannedMovement(
            name: "Thruster",
            rawName: "Thruster 43/30 kg",
            loads: [ScannedLoad(tier: .single, men: 43, women: 30, unit: .kg)]
        )
        let calRow = ScannedMovement(name: "Cal Row", targetUnit: .calories)
        let workout = try ScannedBoardBuilders.workout(
            ScannedBoardBuilders.section(kind: .conditioning, format: .forTime, repScheme: [21, 15, 9], movements: [thruster, calRow])
        )
        try #require(workout.exercises.count == 2)

        #expect(workout.repScheme == [21, 15, 9])
        #expect(workout.rounds == 3)
        #expect(workout.exercises[0].plannedSets?.map(\.reps) == [21, 15, 9])
        #expect(workout.exercises[0].plannedSets?.allSatisfy { $0.unit == nil } == true)
        #expect(workout.exercises[0].weight == WeightConfiguration(men: 43, women: 30))
        #expect(workout.exercises[1].plannedSets?.map(\.reps) == [21, 15, 9])
        #expect(workout.exercises[1].plannedSets?.allSatisfy { $0.unit == .calories } == true)
    }

    @Test(
        "A ladder over a calorie, distance or time movement keeps that unit on every rung",
        arguments: [
            ("Cal Row", ScannedTargetUnit.calories, SetUnit.calories),
            ("Run", .meters, .meters),
            ("Plank", .seconds, .seconds),
        ]
    )
    func ladderKeepsTheMovementUnit(name: String, targetUnit: ScannedTargetUnit, setUnit: SetUnit) throws {
        let movement = ScannedMovement(name: name, targetUnit: targetUnit)
        let exercise = try ScannedBoardBuilders.exercise(movement, kind: .conditioning, format: .forTime, repScheme: [21, 15, 9])

        #expect(exercise.plannedSets?.map(\.reps) == [21, 15, 9])
        #expect(exercise.plannedSets?.allSatisfy { $0.unit == setUnit } == true)
    }

    @Test(
        "A movement with its own fixed metres, calories or seconds keeps them under a ladder",
        arguments: [
            ("Run", 400.0, ScannedTargetUnit.meters, ExerciseTarget.meters(400)),
            ("Cal Row", 10.0, .calories, .calories(10)),
            ("Plank", 30.0, .seconds, .seconds(30)),
        ]
    )
    func ladderKeepsFixedUnitAmounts(name: String, value: Double, unit: ScannedTargetUnit, expected: ExerciseTarget) throws {
        let movement = ScannedMovement(name: name, targetValue: value, targetUnit: unit)
        let exercise = try ScannedBoardBuilders.exercise(movement, kind: .conditioning, format: .forTime, repScheme: [30, 20, 10, 5])

        #expect(exercise.target == expected)
        #expect(exercise.plannedSets == nil)
    }

    @Test("A ladder over km, minutes or laps has no matching set unit and stays plain rungs", arguments: [ScannedTargetUnit.km, .minutes, .laps])
    func ladderWithoutSetUnitStaysPlain(unit: ScannedTargetUnit) throws {
        let movement = ScannedMovement(name: "Movement", targetUnit: unit)
        let exercise = try ScannedBoardBuilders.exercise(movement, kind: .conditioning, format: .forTime, repScheme: [3, 2, 1])

        #expect(exercise.plannedSets?.map(\.reps) == [3, 2, 1])
        #expect(exercise.plannedSets?.allSatisfy { $0.unit == nil } == true)
    }

    @Test("A ladder of sets with mixed units gets no suffix")
    func mixedUnitLadderHasNoSuffix() throws {
        let sets = [ScannedSet(value: 400, unit: .meters), ScannedSet(value: 15, unit: .calories)]
        let exercise = try ScannedBoardBuilders.exercise(ScannedMovement(name: "Movement", sets: sets))

        #expect(exercise.info?.components(separatedBy: ", ").first == "400-15")
    }

    @Test("A rep fixed amount under a ladder is a known gap", arguments: [
            ("Thruster", 10.0, ScannedTargetUnit.reps, ExerciseTarget.reps(10)),
            ("Run", 0.4, .km, .meters(400)),
            ("Jog", 3.0, .minutes, .minutes(3)),
            ("Run", 2.0, .laps, .laps(2)),
        ]
    )
    func ladderKeepsFixedRepsKmMinutesLaps(name: String, value: Double, unit: ScannedTargetUnit, expected: ExerciseTarget) throws {
        let movement = ScannedMovement(name: name, targetValue: value, targetUnit: unit)
        let exercise = try ScannedBoardBuilders.exercise(movement, kind: .conditioning, format: .forTime, repScheme: [21, 15, 9])

        withKnownIssue("M-A1: the ladder overwrites the movement, so its own fixed amount is dropped from the target") {
            #expect(exercise.target == expected)
        }
    }

    // MARK: - Written sets

    @Test(
        "Written sets keep their unit on every planned set",
        arguments: [
            (SetUnit.meters, [400.0, 800, 1200]),
            (.calories, [15.0, 12, 9]),
            (.seconds, [60.0, 45, 30]),
        ]
    )
    func plannedSetsKeepTheirUnit(unit: SetUnit, values: [Double]) throws {
        let movement = ScannedMovement(name: "Movement", sets: values.map { ScannedSet(value: $0, unit: unit) })
        let exercise = try ScannedBoardBuilders.exercise(movement)

        #expect(exercise.plannedSets?.map(\.reps) == values.map { Int($0) })
        #expect(exercise.plannedSets?.allSatisfy { $0.unit == unit } == true)
        #expect(exercise.target == nil)
    }

    @Test("A written rep ladder reads as plain numbers", arguments: [[21.0, 15, 9], [10.0, 8, 6, 4]])
    func repLadderSummaryStaysPlain(values: [Double]) throws {
        let movement = ScannedMovement(name: "Thruster", sets: values.map { ScannedSet(value: $0) })
        let exercise = try ScannedBoardBuilders.exercise(movement)

        #expect(exercise.info == values.map { String(Int($0)) }.joined(separator: "-"))
    }

    @Test(
        "A written ladder of sets names its unit in the summary",
        arguments: [
            ("Run", SetUnit.meters, [400.0, 800, 1200], "400-800-1200 m"),
            ("Cal Row", .calories, [15.0, 12, 9], "15-12-9 cal"),
            ("Plank", .seconds, [60.0, 45, 30], "60-45-30 s"),
        ]
    )
    func ladderSummaryNamesItsUnit(name: String, unit: SetUnit, values: [Double], expectedPrefix: String) throws {
        let movement = ScannedMovement(name: name, sets: values.map { ScannedSet(value: $0, unit: unit) })
        let exercise = try ScannedBoardBuilders.exercise(movement)

        #expect(exercise.info?.components(separatedBy: ", ").first == expectedPrefix)
    }

    @Test(
        "Identical written sets name their unit in the summary",
        arguments: [
            (SetUnit.meters, 500.0, "4×500 m"),
            (.calories, 15.0, "4×15 cal"),
            (.seconds, 30.0, "4×30 s"),
            (.reps, 8.0, "4×8"),
        ]
    )
    func identicalSetsSummaryNamesTheUnit(unit: SetUnit, value: Double, expectedPrefix: String) throws {
        let movement = ScannedMovement(name: "Movement", sets: Array(repeating: ScannedSet(value: value, unit: unit), count: 4))
        let exercise = try ScannedBoardBuilders.exercise(movement)

        #expect(exercise.info?.hasPrefix(expectedPrefix) == true)
    }

    // MARK: - Block type from written sets

    @Test(
        "A conditioning block with written rep or time sets is set work, not an AMRAP",
        arguments: [
            ("Back Squat", SetUnit.reps, 5.0),
            ("Plank", .seconds, 30.0),
        ]
    )
    func repAndTimeSetsAreNotAnAmrap(name: String, unit: SetUnit, value: Double) throws {
        let movement = ScannedMovement(name: name, sets: Array(repeating: ScannedSet(value: value, unit: unit), count: 4))
        let workout = try ScannedBoardBuilders.workout(ScannedBoardBuilders.section(kind: .conditioning, movements: [movement]))

        #expect(workout.type != .amrap)
        #expect(workout.timeCap == nil)
    }

    @Test(
        "A conditioning block with written distance or calorie sets is not an AMRAP with a default cap",
        arguments: [
            ("Row", SetUnit.meters, 500.0),
            ("Cal Row", .calories, 15.0),
        ]
    )
    func distanceAndCalorieSetsAreNotAnAmrap(name: String, unit: SetUnit, value: Double) throws {
        let movement = ScannedMovement(name: name, sets: Array(repeating: ScannedSet(value: value, unit: unit), count: 4))
        let workout = try ScannedBoardBuilders.workout(ScannedBoardBuilders.section(kind: .conditioning, movements: [movement]))

        #expect(workout.type != .amrap)
        #expect(workout.timeCap == nil)
    }

    @Test("A conditioning block with no written sets stays an AMRAP with the default cap")
    func conditioningWithoutSetsIsAnAmrap() throws {
        let burpee = ScannedMovement(name: "Burpee", targetValue: 10)
        let workout = try ScannedBoardBuilders.workout(ScannedBoardBuilders.section(kind: .conditioning, movements: [burpee]))

        #expect(workout.type == .amrap)
        #expect(workout.timeCap == 15)
    }

    // MARK: - Target units

    @Test(
        "Every target unit lands in its own plan target",
        arguments: [
            (ScannedTargetUnit.reps, 21.0, ExerciseTarget.reps(21)),
            (.seconds, 45.0, .seconds(45)),
            (.minutes, 2.0, .minutes(2)),
            (.meters, 400.0, .meters(400)),
            (.km, 5.0, .meters(5000)),
            (.km, 1.5, .meters(1500)),
            (.calories, 15.0, .calories(15)),
            (.laps, 3.0, .laps(3)),
        ]
    )
    func targetUnitMapsToPlanTarget(unit: ScannedTargetUnit, value: Double, expected: ExerciseTarget) throws {
        let exercise = try ScannedBoardBuilders.exercise(ScannedMovement(name: "Movement", targetValue: value, targetUnit: unit))

        #expect(exercise.target == expected)
        #expect(exercise.weight == nil)
        #expect(exercise.loadTiers == nil)
    }

    // MARK: - Men / women pairs

    @Test(
        "A men/women pair keeps the men's target and the women's value, and never becomes a load",
        arguments: [
            ("Cal Row", ScannedTargetUnit.calories, 15.0, 12.0, ExerciseTarget.calories(15), "15/12"),
            ("Row", .meters, 500.0, 400.0, .meters(500), "500/400"),
            ("Plank", .seconds, 60.0, 45.0, .seconds(60), "60/45"),
            ("Wall Ball", .reps, 9.0, 6.0, .reps(9), "9/6"),
        ]
    )
    func pairKeepsBothValues(
        name: String,
        unit: ScannedTargetUnit,
        men: Double,
        women: Double,
        expected: ExerciseTarget,
        pair: String
    ) throws {
        let movement = ScannedMovement(name: name, targetValue: men, targetUnit: unit, targetValueWomen: women)
        let exercise = try ScannedBoardBuilders.exercise(movement)

        #expect(exercise.target == expected)
        #expect(exercise.info?.contains(pair) == true)
        #expect(exercise.weight == nil)
        #expect(exercise.loadTiers == nil)
        #expect(exercise.plannedSets == nil)
    }

    @Test(
        "An equal men/women pair is one amount with no pair text",
        arguments: [
            ("Cal Row", ScannedTargetUnit.calories, 15.0, ExerciseTarget.calories(15)),
            ("Row", .meters, 500.0, .meters(500)),
            ("Plank", .seconds, 45.0, .seconds(45)),
            ("Pull-up", .reps, 10.0, .reps(10)),
            ("Run", .km, 1.0, .meters(1000)),
            ("Jog", .minutes, 3.0, .minutes(3)),
            ("Run", .laps, 3.0, .laps(3)),
        ]
    )
    func equalPairIsOneAmount(name: String, unit: ScannedTargetUnit, value: Double, expected: ExerciseTarget) throws {
        for womenCopied in [false, true] {
            let movement = ScannedMovement(name: name, targetValue: value, targetUnit: unit, targetValueWomen: womenCopied ? value : 0)
            let exercise = try ScannedBoardBuilders.exercise(movement)

            #expect(exercise.target == expected, "womenCopied: \(womenCopied)")
            #expect(exercise.info == nil, "womenCopied: \(womenCopied)")
        }
    }

    @Test("Cal Row 15/12 keeps 15 calories for the men and 12 for the women without any kilograms")
    func calRowPairStaysInCalories() throws {
        let movement = ScannedMovement(name: "Cal Row", rawName: "Cal Row 15/12", targetValue: 15, targetUnit: .calories, targetValueWomen: 12)
        let exercise = try ScannedBoardBuilders.exercise(movement, kind: .conditioning, format: .forTime)

        #expect(exercise.target == .calories(15))
        #expect(exercise.info?.contains("15/12 calories") == true)
        #expect(exercise.weight == nil)
        #expect(exercise.loadTiers == nil)
    }

    // MARK: - Kilometres

    @Test("Run 0.4/0.3 km becomes a 400 m target")
    func kilometreRunBecomesMeters() throws {
        let run = ScannedMovement(name: "Run", rawName: "Run 0.4/0.3 km", targetValue: 0.4, targetUnit: .km, targetValueWomen: 0.3)
        let exercise = try ScannedBoardBuilders.exercise(run)

        #expect(exercise.target == .meters(400))
        #expect(exercise.weight == nil)
    }

    @Test("Run 0.4/0.3 km shows the women's distance, not 0/0 km")
    func kilometreRunPairIsNotTruncated() throws {
        let run = ScannedMovement(name: "Run", rawName: "Run 0.4/0.3 km", targetValue: 0.4, targetUnit: .km, targetValueWomen: 0.3)
        let info = try ScannedBoardBuilders.exercise(run).info ?? ""

        withKnownIssue("M-A5: Int() truncates 0.4 and 0.3 so the info line reads 0/0 km") {
            #expect(!info.contains("0/0"))
        }
        withKnownIssue("M-A5: the 300 m (0.3 km) women's value is not shown") {
            #expect(info.contains("300") || info.contains("0.3"))
        }
    }

    // MARK: - Rep ranges

    @Test("A rep range is written in reps")
    func repRangeIsInReps() throws {
        let squat = ScannedMovement(name: "Back Squat", targetValue: 8, repRangeMax: 12)
        let exercise = try ScannedBoardBuilders.exercise(squat)

        #expect(exercise.info?.contains("8-12 reps") == true)
    }

    @Test(
        "A range over calories, meters or seconds is not labelled reps",
        arguments: [
            ("Cal Row", ScannedTargetUnit.calories, 12.0, 15),
            ("Row", .meters, 400.0, 600),
            ("Plank", .seconds, 30.0, 45),
        ]
    )
    func nonRepRangeIsNotLabelledReps(name: String, unit: ScannedTargetUnit, low: Double, high: Int) throws {
        let movement = ScannedMovement(name: name, targetValue: low, targetUnit: unit, repRangeMax: high)
        let info = try ScannedBoardBuilders.exercise(movement).info ?? ""

        #expect(info.contains("\(Int(low))-\(high)"))
        withKnownIssue("M-A4: the range line always ends in reps, whatever targetUnit the movement has") {
            #expect(!info.contains("reps"))
        }
    }

    // MARK: - Heights

    @Test("A box jump height the board wrote in the notes is passed through to the block notes", arguments: [[], [21, 15, 9]])
    func boxJumpHeightNoteIsPassedThrough(ladder: [Int]) throws {
        let jump = ScannedMovement(name: "Box Jump", rawName: "Box Jump 24/20\"", targetValue: ladder.isEmpty ? 12 : 0)
        let workout = try ScannedBoardBuilders.workout(
            ScannedBoardBuilders.section(
                kind: .conditioning,
                format: .forTime,
                repScheme: ladder,
                notes: "Box 24/20 in",
                movements: [jump]
            )
        )
        let exercise = try #require(workout.exercises.first)

        #expect(exercise.weight == nil)
        #expect(exercise.loadTiers == nil)
        #expect(workout.notes?.contains("24/20") == true)
    }

    @Test("A box jump height the model read as a kilogram load does not reach the plan as a weight")
    func boxJumpHeightReadAsKilogramsIsNotAWeight() throws {
        let jump = ScannedMovement(
            name: "Box Jump",
            rawName: "Box Jump 24/20\"",
            targetValue: 12,
            loads: [ScannedLoad(tier: .rx, men: 24, women: 20, unit: .kg)]
        )
        let exercise = try ScannedBoardBuilders.exercise(jump, kind: .conditioning, format: .forTime)

        withKnownIssue("M-A9: nothing stops a height read as 24/20 kg from becoming the exercise weight") {
            #expect(exercise.weight == nil)
        }
        withKnownIssue("M-A9: the height also survives as a load tier shown to the athlete") {
            #expect(exercise.loadTiers == nil)
        }
    }

    // MARK: - Absurd numbers

    @Test(
        "An absurd target value never crashes the mapper",
        arguments: [ScannedTargetUnit.reps, .km, .calories, .meters, .seconds]
    )
    func absurdTargetDoesNotCrash(unit: ScannedTargetUnit) throws {
        for absurd in [1e20, -1e20, Double.nan, Double.infinity] {
            let movement = ScannedMovement(name: "Movement", targetValue: absurd, targetUnit: unit, targetValueWomen: absurd)
            let workout = try ScannedBoardBuilders.workout(ScannedBoardBuilders.section(movements: [movement]))
            #expect(workout.exercises.count == 1)
        }
    }

    @Test(
        "An absurd set value never crashes the mapper",
        arguments: [SetUnit.reps, .meters, .calories, .seconds]
    )
    func absurdSetValueDoesNotCrash(unit: SetUnit) throws {
        for absurd in [1e20, -1e20, Double.nan, Double.infinity] {
            let movement = ScannedMovement(name: "Movement", sets: [ScannedSet(value: absurd, unit: unit)])
            let workout = try ScannedBoardBuilders.workout(ScannedBoardBuilders.section(movements: [movement]))
            #expect(workout.exercises.count == 1)
        }
    }
}
