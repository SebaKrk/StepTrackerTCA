//
//  ExerciseLogInputEntryTargetTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba
//

import Testing

@testable import SharedModels

/// The result field of a "max" exercise: which unit it counts and how the typed number is stored.
@Suite("Exercise log input entry target")
struct ExerciseLogInputEntryTargetTests {

    /// Calories, metres and seconds give a unit to count in.
    @Test(
        "A max exercise in calories, metres or seconds counts in that unit",
        arguments: [
            (SetUnit.calories, ExerciseTarget.calories(0)),
            (.meters, .meters(0)),
            (.seconds, .seconds(0)),
        ]
    )
    func maxUnitGivesAnEntryTarget(unit: SetUnit, expected: ExerciseTarget) {
        #expect(ExerciseLogInput(maxEffortUnit: unit).entryTarget == expected)
    }

    /// Reps store bare, so there is no unit label to show.
    @Test("A max exercise in reps or with no unit has no entry target")
    func repsAndNoUnitGiveNoTarget() {
        #expect(ExerciseLogInput(maxEffortUnit: .reps).entryTarget == nil)
        #expect(ExerciseLogInput().entryTarget == nil)
    }

    /// A plan target is the prescribed unit; a leftover max unit must not override it.
    @Test("The plan's target wins over the max unit")
    func planTargetWins() {
        let input = ExerciseLogInput(target: .meters(500), maxEffortUnit: .calories)

        #expect(input.entryTarget == .meters(500))
    }

    /// The typed number is saved with its unit, which is what the result headline shows.
    @Test("A typed calorie total is stored with its unit")
    func typedTotalIsStoredWithItsUnit() {
        let input = ExerciseLogInput(maxEffortUnit: .calories)

        #expect(input.entryTarget?.stored(entered: "267") == "267 cal")
    }
}
