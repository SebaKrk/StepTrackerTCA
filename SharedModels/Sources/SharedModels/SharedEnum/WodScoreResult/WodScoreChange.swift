//
//  WodScoreChange.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import Foundation

/// Difference between two results of the same WOD.
public struct WodScoreChange: Equatable, Sendable {

    // MARK: - Properties

    /// Whether the newer result is better than the older one.
    public let isImprovement: Bool

    /// Whether the number went up; picks the arrow direction.
    public let isIncrease: Bool

    /// Size of the difference, formatted like the result itself.
    public let magnitude: String

    // MARK: - Init

    /// Fails when the results are of different kinds, equal, or not comparable.
    public init?(from older: WodScoreResult, to newer: WodScoreResult) {
        switch (older, newer) {
        case let (.forTime(old), .forTime(new)) where Int(old) != Int(new):
            let seconds = abs(Int(new) - Int(old))
            self.init(
                isImprovement: new < old,
                isIncrease: new > old,
                magnitude: String(format: "%d:%02d", seconds / 60, seconds % 60)
            )

        // Differences below the displayed 0.1 kg precision would read as "0 kg".
        case let (.forLoad(old), .forLoad(new)) where (abs(new - old) * 10).rounded() >= 1:
            let kilograms = abs(new - old).formatted(.number.precision(.fractionLength(0...1)))
            self.init(isImprovement: new > old, isIncrease: new > old, magnitude: "\(kilograms) kg")

        case let (.forReps(old), .forReps(new)) where old != new:
            self.init(isImprovement: new > old, isIncrease: new > old, magnitude: "\(abs(new - old)) reps")

        case let (.amrap(oldRounds, _), .amrap(newRounds, _)) where oldRounds != newRounds:
            self.init(
                isImprovement: newRounds > oldRounds,
                isIncrease: newRounds > oldRounds,
                magnitude: "\(abs(newRounds - oldRounds)) rds"
            )

        case let (.amrap(_, oldReps), .amrap(_, newReps)) where oldReps != newReps:
            self.init(
                isImprovement: newReps > oldReps,
                isIncrease: newReps > oldReps,
                magnitude: "\(abs(newReps - oldReps)) reps"
            )

        // Remaining reps only compare under the same cap; fewer left is better.
        case let (.timeCap(oldCap, oldLeft), .timeCap(newCap, newLeft)) where oldCap == newCap && oldLeft != newLeft:
            self.init(
                isImprovement: newLeft < oldLeft,
                isIncrease: newLeft > oldLeft,
                magnitude: "\(abs(newLeft - oldLeft)) reps"
            )

        default:
            return nil
        }
    }

    /// Memberwise init, kept private so a change always comes from two results.
    private init(isImprovement: Bool, isIncrease: Bool, magnitude: String) {
        self.isImprovement = isImprovement
        self.isIncrease = isIncrease
        self.magnitude = magnitude
    }
}
