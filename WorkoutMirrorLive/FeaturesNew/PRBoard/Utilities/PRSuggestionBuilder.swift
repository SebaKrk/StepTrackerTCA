//
//  PRSuggestionBuilder.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 05/09/2026.
//

import Foundation
import SharedModels

/// Pure derivation of PR suggestions from the draft results + board history.
/// Lifts suggest their heaviest set; a block named after a benchmark suggests its
/// score. Timed cardio is still entered by hand.
enum PRSuggestionBuilder {

    /// A movement with the score the draft puts forward for it.
    private typealias Candidate = (movement: PRMovement, score: PRScoreValue)

    /// The editor's time wheels stop at 99:59, so a longer time cannot be prefilled.
    private static let longestSuggestedSeconds = 100 * 60

    /// Suggestions for the committed results, in the order their movements first appear.
    static func suggestions(
        results: [WorkoutSessionResult],
        entries: [PREntry]
    ) -> [PRSuggestion] {
        // Best candidate per movement, across all cards.
        var best: [String: Candidate] = [:]
        var order: [String] = []
        for result in results {
            for candidate in candidates(in: result) {
                if let current = best[candidate.movement.id] {
                    if PRResolver.isBetter(candidate.score, than: current.score) {
                        best[candidate.movement.id] = candidate
                    }
                } else {
                    best[candidate.movement.id] = candidate
                    order.append(candidate.movement.id)
                }
            }
        }

        return order.compactMap { movementId in
            guard let candidate = best[movementId] else { return nil }
            let history = entries.filter { $0.movementId == movementId }
            // `best` is Rx-first, so a scaled result under an Rx record is entered by hand.
            let boardBest = PRResolver.summary(for: candidate.movement, entries: history).best
            guard let boardBest else {
                // No entries yet — a first result is worth seeding the board.
                return PRSuggestion(movement: candidate.movement, score: candidate.score, previousBest: nil)
            }
            // A mismatched-type best (D4 fallback) is never beaten, so it yields no suggestion.
            guard PRResolver.isBetter(candidate.score, than: boardBest.score) else { return nil }
            return PRSuggestion(movement: candidate.movement, score: candidate.score, previousBest: boardBest.score)
        }
    }

    // MARK: - Private

    /// A scored benchmark block yields that one score; any other block yields the heaviest set of each bridged lift.
    private static func candidates(in result: WorkoutSessionResult) -> [Candidate] {
        if let benchmark = PRCatalog.benchmark(named: result.name),
           let score = benchmarkScore(of: result, for: benchmark) {
            // A scored benchmark is one result — its loads say nothing about a lift's record.
            return [(movement: benchmark, score: score)]
        }
        // Per-set weights first, then the single-field `actualWeight` (heavy singles land there).
        return result.exercises.compactMap { exercise -> Candidate? in
            guard
                let type = exercise.exerciseType,
                let movement = PRCatalog.weightMovement(for: type),
                let heaviest = exercise.sets?.compactMap(\.weight).max() ?? exercise.actualWeight,
                heaviest > 0
            else { return nil }
            return (movement: movement, score: .weight(kilograms: heaviest))
        }
    }

    /// The benchmark's score in the board's own shape; nil when the block has no usable result of that kind.
    private static func benchmarkScore(of result: WorkoutSessionResult, for benchmark: PRMovement) -> PRScoreValue? {
        switch (benchmark.scoreType, result.scoreResult) {
        case let (.time, .forTime(time)):
            guard time.isFinite, time > 0, time < Double(longestSuggestedSeconds) else { return nil }
            let seconds = Int(time.rounded())
            return seconds > 0 && seconds < longestSuggestedSeconds ? .time(seconds: seconds) : nil
        case let (.amrap, .amrap(rounds, extraReps)):
            return rounds + extraReps > 0 ? .amrap(rounds: rounds, extraReps: extraReps) : nil
        default:
            return nil
        }
    }
}
