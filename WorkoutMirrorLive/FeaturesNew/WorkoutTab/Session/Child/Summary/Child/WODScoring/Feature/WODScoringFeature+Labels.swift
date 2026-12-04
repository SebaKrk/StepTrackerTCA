//
//  WODScoringFeature+Labels.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba
//

import Foundation
import SharedModels

extension WODScoringFeature.State {

    /// A block of several lifts that share the strength set table.
    var isMultiExerciseStrength: Bool {
        wodType.isStrength && result.exercises.count > 1
    }

    /// Rounds of several unloaded movements share the strength set table but are not strength work.
    var roundsBlockCount: Int? {
        guard isMultiExerciseStrength,
              let rounds, rounds > 1,
              !result.exercises.contains(where: \.offersWeightInSets) else { return nil }
        return rounds
    }

    /// Header chip: the rounds of an unloaded block, Weightlifting, Strength, or the block's own name.
    var chipTitle: String {
        if let rounds = roundsBlockCount { return String(localized: "\(rounds) rounds", bundle: .main) }
        if wodType == .olympicWeightlifting { return MovementCategory.olympicLifting.displayName }
        return wodType.isStrength ? String(localized: "Strength", bundle: .main) : result.name
    }

    /// Label of the button on an empty card.
    var emptyActionTitle: String {
        wodType.isStrength && roundsBlockCount == nil
            ? String(localized: "Enter sets", bundle: .main)
            : String(localized: "Enter results", bundle: .main)
    }

    /// The cap of an unfinished attempt as a clock ("15:00"), or "No cap" when the plan has none.
    var capScoreText: String {
        capMinutes.map { "\($0):00" } ?? String(localized: "No cap", bundle: .main)
    }
}
