//
//  PercentLadder.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import Foundation

/// The percentages a plan prescribes for one movement, next to the athlete's record.
public struct PercentLadder: Identifiable, Equatable, Sendable {

    /// Id of the planned exercise the ladder belongs to.
    public let id: UUID

    /// Name of the movement as the plan shows it.
    public let exerciseName: String

    /// The athlete's best weight for the movement; nil when there is none.
    public let recordKilograms: Double?

    /// Day the record was set; nil when there is no record.
    public let recordDate: Date?

    /// Whether the record catalog has a movement this exercise can be measured against.
    public let canHoldRecord: Bool

    /// Prescribed percentages in plan order.
    public let rows: [PercentLadderRow]

    public init(
        id: UUID,
        exerciseName: String,
        recordKilograms: Double?,
        recordDate: Date?,
        canHoldRecord: Bool,
        rows: [PercentLadderRow]
    ) {
        self.id = id
        self.exerciseName = exerciseName
        self.recordKilograms = recordKilograms
        self.recordDate = recordDate
        self.canHoldRecord = canHoldRecord
        self.rows = rows
    }
}
