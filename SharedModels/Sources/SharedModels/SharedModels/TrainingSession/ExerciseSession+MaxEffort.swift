//
//  ExerciseSession+MaxEffort.swift
//  SharedModels
//
//  Created by Sebastian Ściuba
//

import Foundation

extension ExerciseSession {

    /// The non-reps unit a "max" exercise is entered in: its own, else the movement's usual; `nil` otherwise.
    public var maxEffortCountUnit: SetUnit? {
        guard isMaxEffort, target == nil else { return nil }
        let unit = maxEffortUnit ?? type.defaultMaxEffortUnit
        return unit == .reps ? nil : unit
    }
}
