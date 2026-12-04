//
//  LadderScoreTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba on 03/12/2026.
//

import Testing

@testable import SharedModels

struct LadderScoreTests {

    /// Bar muscle-ups 15-12-9 and burpees 45-36-27, the board of the 2.12 class.
    private let ladders = [[15, 12, 9], [45, 36, 27]]

    /// Two whole rounds and 19 reps of the third: nine muscle-ups, then ten burpees.
    @Test("S14 · Stopping in the burpees of the third round")
    func s14_stopInTheBurpeesOfTheThirdRound() {
        let muscleUps = LadderScore.reps(ladders: ladders, movementIndex: 0, completedRounds: 2, extraReps: 19)
        let burpees = LadderScore.reps(ladders: ladders, movementIndex: 1, completedRounds: 2, extraReps: 19)

        #expect(muscleUps == 36)
        #expect(burpees == 91)
    }

    /// Five loose reps of the third round are all muscle-ups; the burpees have not started.
    @Test("S14 · Stopping in the muscle-ups of the third round")
    func s14_stopInTheMuscleUpsOfTheThirdRound() {
        let muscleUps = LadderScore.reps(ladders: ladders, movementIndex: 0, completedRounds: 2, extraReps: 5)
        let burpees = LadderScore.reps(ladders: ladders, movementIndex: 1, completedRounds: 2, extraReps: 5)

        #expect(muscleUps == 32)
        #expect(burpees == 81)
    }

    /// One shared ladder keeps the count it always gave.
    @Test("S14 · A shared ladder matches the single-ladder count")
    func s14_sharedLadderMatchesTheSingleLadderOverload() {
        let shared = LadderScore.reps(ladder: [21, 15, 9], movementIndex: 1, completedRounds: 1, extraReps: 25)
        let perMovement = LadderScore.reps(
            ladders: [[21, 15, 9], [21, 15, 9]], movementIndex: 1, completedRounds: 1, extraReps: 25
        )

        #expect(shared == perMovement)
        #expect(shared == 21 + 10)
    }
}
