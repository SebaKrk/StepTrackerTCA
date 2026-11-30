//
//  ExerciseType+MaxEffort.swift
//  SharedModels
//
//  Created by Sebastian Ściuba
//

import Foundation

extension ExerciseType {

    /// What a "max" result of this movement counts: calories on an erg, repetitions otherwise.
    public var defaultMaxEffortUnit: SetUnit {
        switch self {
        case .rowing, .skiErg, .assaultBike, .cycling, .anyMachine: .calories
        default: .reps
        }
    }
}
