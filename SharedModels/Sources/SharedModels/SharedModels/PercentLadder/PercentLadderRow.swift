//
//  PercentLadderRow.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import Foundation

/// One prescribed percentage of a movement, converted to kilograms when the record is known.
public struct PercentLadderRow: Identifiable, Equatable, Sendable {

    /// Position of the row within its ladder.
    public let id: Int

    /// Index of the planned set the row comes from; nil when it comes from a load tier.
    public let setIndex: Int?

    /// Prescribed repetitions; nil when the plan gives the percentage without a set scheme.
    public let reps: Int?

    /// Percent of the record written in the plan.
    public let percent: Double

    /// Load in kilograms; nil until the athlete has a record for the movement.
    public let kilograms: Double?

    public init(id: Int, setIndex: Int?, reps: Int?, percent: Double, kilograms: Double?) {
        self.id = id
        self.setIndex = setIndex
        self.reps = reps
        self.percent = percent
        self.kilograms = kilograms
    }
}
