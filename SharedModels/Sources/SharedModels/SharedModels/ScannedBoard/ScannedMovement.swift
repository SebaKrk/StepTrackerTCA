//
//  ScannedMovement.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 29/10/2026.
//

import Foundation

/// One movement line of a block. Sentinels instead of optionals: 0, "" and [] mean "not on the board".
public struct ScannedMovement: Codable, Sendable, Equatable {
    /// Normalised movement name the catalog can match ("kettlebell swing").
    public let name: String

    /// Exactly as written, for the unknown-exercise radar.
    public let rawName: String

    /// Where the movement sits in the WOD; `round` unless marked otherwise.
    public let segment: MovementSegment

    /// Single target of the movement; 0 when `sets` or the section's rep scheme carry the numbers.
    public let targetValue: Double

    /// Unit of `targetValue`.
    public let targetUnit: ScannedTargetUnit

    /// Women's half of an Rx split ("12/9 cal row" → 12 in `targetValue`, 9 here); 0 when the board writes one number.
    public let targetValueWomen: Double

    /// Upper bound of a rep range ("8-12" → target 8, max 12); 0 when none.
    public let repRangeMax: Int

    /// "8/8", "10 per side": the target is per limb.
    public let perSide: Bool

    /// "max reps" / "max cal": there is no target.
    public let maxEffort: Bool

    /// Set scheme, one entry per set; empty for WOD movements.
    public let sets: [ScannedSet]

    /// Load options printed after the movement; empty when the load sits in `sets`.
    public let loads: [ScannedLoad]

    /// Rest after each set in seconds; 0 when no rest is written.
    public let restAfterSetSec: Int

    /// Alternative movements: "row or run" → ["running"].
    public let alternatives: [String]

    /// Movements of a bar complex in order, when the board names them; empty for an ordinary movement.
    public let complexParts: [String]

    public init(
        name: String,
        rawName: String = "",
        segment: MovementSegment = .round,
        targetValue: Double = 0,
        targetUnit: ScannedTargetUnit = .reps,
        targetValueWomen: Double = 0,
        repRangeMax: Int = 0,
        perSide: Bool = false,
        maxEffort: Bool = false,
        sets: [ScannedSet] = [],
        loads: [ScannedLoad] = [],
        restAfterSetSec: Int = 0,
        alternatives: [String] = [],
        complexParts: [String] = []
    ) {
        self.name = name
        self.rawName = rawName
        self.segment = segment
        self.targetValue = targetValue
        self.targetUnit = targetUnit
        self.targetValueWomen = targetValueWomen
        self.repRangeMax = repRangeMax
        self.perSide = perSide
        self.maxEffort = maxEffort
        self.sets = sets
        self.loads = loads
        self.restAfterSetSec = restAfterSetSec
        self.alternatives = alternatives
        self.complexParts = complexParts
    }

    /// Decodes a movement written before bar complexes existed: the missing key means "no parts".
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try container.decode(String.self, forKey: .name)
        self.rawName = try container.decode(String.self, forKey: .rawName)
        self.segment = try container.decode(MovementSegment.self, forKey: .segment)
        self.targetValue = try container.decode(Double.self, forKey: .targetValue)
        self.targetUnit = try container.decode(ScannedTargetUnit.self, forKey: .targetUnit)
        self.targetValueWomen = try container.decode(Double.self, forKey: .targetValueWomen)
        self.repRangeMax = try container.decode(Int.self, forKey: .repRangeMax)
        self.perSide = try container.decode(Bool.self, forKey: .perSide)
        self.maxEffort = try container.decode(Bool.self, forKey: .maxEffort)
        self.sets = try container.decode([ScannedSet].self, forKey: .sets)
        self.loads = try container.decode([ScannedLoad].self, forKey: .loads)
        self.restAfterSetSec = try container.decode(Int.self, forKey: .restAfterSetSec)
        self.alternatives = try container.decode([String].self, forKey: .alternatives)
        self.complexParts = try container.decodeIfPresent([String].self, forKey: .complexParts) ?? []
    }
}
