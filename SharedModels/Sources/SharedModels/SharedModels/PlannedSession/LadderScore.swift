//
//  LadderScore.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 07/11/2026.
//

import Foundation

/// Reps one movement has completed when a rep-ladder WOD stops part-way.
///
/// The partial round is counted in board order across every movement, the way a
/// scoreboard counts it: in a round of 7 with three movements, 4 reps means four
/// of the first movement and none of the other two.
public enum LadderScore {

    /// Reps `movementIndex` has done after `completedRounds` whole rounds plus `extraReps` of the next.
    public static func reps(
        ladder: [Int],
        movementIndex: Int,
        completedRounds: Int,
        extraReps: Int
    ) -> Int {
        reps(
            ladders: Array(repeating: ladder, count: movementIndex + 1),
            movementIndex: movementIndex,
            completedRounds: completedRounds,
            extraReps: extraReps
        )
    }

    /// The same count for movements that each follow a ladder of their own ("15-12-9" and "45-36-27" in one round).
    ///
    /// `ladders` holds one ladder per movement in board order; an empty one means the round owes nothing for it.
    public static func reps(
        ladders: [[Int]],
        movementIndex: Int,
        completedRounds: Int,
        extraReps: Int
    ) -> Int {
        guard ladders.indices.contains(movementIndex), movementIndex >= 0 else { return 0 }
        let own = ladders[movementIndex]
        let whole = own.prefix(max(0, completedRounds)).reduce(0, +)
        guard completedRounds >= 0, own.indices.contains(completedRounds) else { return whole }
        let owedToEarlierMovements = ladders.prefix(movementIndex).reduce(0) { $0 + rung(of: $1, at: completedRounds) }
        return whole + min(max(extraReps - owedToEarlierMovements, 0), own[completedRounds])
    }

    /// What one round asks of a movement; zero past the end of its ladder.
    public static func rung(of ladder: [Int], at round: Int) -> Int {
        ladder.indices.contains(round) ? ladder[round] : 0
    }
}
