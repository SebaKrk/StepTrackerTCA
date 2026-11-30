//
//  WorkoutSessionResultDerivedTypeTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba
//

import Testing

@testable import SharedModels

/// The history card derives the block type from the saved score; a machine total is a "max" block, not a Tabata.
@Suite("Workout session result derived type")
struct WorkoutSessionResultDerivedTypeTests {

    /// Every exercise counted in a machine unit makes the saved total an AMRAP-style block.
    @Test("A total counted in a machine unit on every exercise is an AMRAP")
    func machineTotalIsAmrap() {
        let result = Self.result(exercises: [
            ExerciseLogInput(maxEffortUnit: .calories),
            ExerciseLogInput(maxEffortUnit: .calories),
        ])

        #expect(result.derivedWodType == .amrap)
    }

    /// One exercise without a unit means the total is a plain rep count.
    @Test("A total with one exercise counted in reps stays a Tabata")
    func mixedTotalStaysTabata() {
        let result = Self.result(exercises: [
            ExerciseLogInput(maxEffortUnit: .calories),
            ExerciseLogInput(),
        ])

        #expect(result.derivedWodType == .tabata)
    }

    /// Old results saved no exercises, so they keep the type they always had.
    @Test("A rep total with no saved exercises stays a Tabata")
    func emptyExercisesStayTabata() {
        #expect(Self.result(exercises: []).derivedWodType == .tabata)
    }

    // MARK: - Helpers

    /// A saved rep total over these exercises.
    private static func result(exercises: [ExerciseLogInput]) -> WorkoutSessionResult {
        WorkoutSessionResult(
            name: "WOD",
            description: "",
            scoreResult: .forReps(reps: 267),
            exercises: exercises
        )
    }
}
