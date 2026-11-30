//
//  ScannedBoardMapperMaxEffortTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba
//

import Testing

@testable import SharedModels

/// Golden tests: a "max cal" or "max m" movement on the board must reach the plan with its unit and no target.
@Suite("Scanned board mapper max effort")
struct ScannedBoardMapperMaxEffortTests {

    // MARK: - Unit kept

    /// A max movement written in calories, distance or time keeps that unit and has no target.
    @Test(
        "A max movement keeps the calorie, metre or second unit and has no target",
        arguments: [
            (ScannedTargetUnit.calories, SetUnit.calories),
            (.meters, .meters),
            (.km, .meters),
            (.seconds, .seconds),
        ]
    )
    func maxMovementKeepsItsUnit(scanned: ScannedTargetUnit, expected: SetUnit) throws {
        let movement = ScannedMovement(name: "Row", targetUnit: scanned, maxEffort: true)
        let exercise = try ScannedBoardBuilders.exercise(movement, kind: .conditioning, format: .maxEffort)

        #expect(exercise.isMaxEffort)
        #expect(exercise.maxEffortUnit == expected)
        #expect(exercise.target == nil)
    }

    /// Reps, minutes and laps have no set unit, so the movement decides what "max" counts.
    @Test("A max movement counted in reps, minutes or laps records no unit", arguments: [ScannedTargetUnit.reps, .minutes, .laps])
    func maxMovementWithoutSetUnitStaysUnitless(scanned: ScannedTargetUnit) throws {
        let movement = ScannedMovement(name: "Pull-ups", targetUnit: scanned, maxEffort: true)
        let exercise = try ScannedBoardBuilders.exercise(movement, kind: .conditioning, format: .maxEffort)

        #expect(exercise.isMaxEffort)
        #expect(exercise.maxEffortUnit == nil)
        #expect(exercise.target == nil)
    }

    /// A fixed amount keeps its target and never carries a max unit.
    @Test("A movement that is not max keeps its target and records no unit")
    func fixedAmountRecordsNoMaxUnit() throws {
        let movement = ScannedMovement(name: "Row", targetValue: 15, targetUnit: .calories)
        let exercise = try ScannedBoardBuilders.exercise(movement, kind: .conditioning, format: .forTime)

        #expect(!exercise.isMaxEffort)
        #expect(exercise.maxEffortUnit == nil)
        #expect(exercise.target == .calories(15))
    }

    // MARK: - What the result card asks for

    /// The row must resolve to the rower, otherwise the calorie fallback below proves nothing.
    @Test("A max calorie row is asked for as one calorie total")
    func maxCalorieRowCountsCalories() throws {
        let movement = ScannedMovement(name: "Row", targetUnit: .calories, maxEffort: true)
        let exercise = try ScannedBoardBuilders.exercise(movement, kind: .conditioning, format: .maxEffort)

        #expect(exercise.type == .rowing)
        #expect(exercise.maxEffortCountUnit == .calories)
    }

    /// The scan fills the unit with reps by default, so a bare "max" row falls back to the rower's calories.
    @Test("A max row with no unit on the board still counts calories")
    func maxRowWithoutUnitFallsBackToCalories() throws {
        let movement = ScannedMovement(name: "Row", maxEffort: true)
        let exercise = try ScannedBoardBuilders.exercise(movement, kind: .conditioning, format: .maxEffort)

        #expect(exercise.type == .rowing)
        #expect(exercise.maxEffortUnit == nil)
        #expect(exercise.maxEffortCountUnit == .calories)
    }

    /// Pull-ups have no machine unit, so "max" stays a rep count and the card keeps asking for reps.
    @Test("A max pull-up block is not counted in a machine unit")
    func maxPullUpsStayInReps() throws {
        let movement = ScannedMovement(name: "Pull-ups", maxEffort: true)
        let exercise = try ScannedBoardBuilders.exercise(movement, kind: .conditioning, format: .maxEffort)

        #expect(exercise.type == .pullUps)
        #expect(exercise.maxEffortCountUnit == nil)
    }
}
