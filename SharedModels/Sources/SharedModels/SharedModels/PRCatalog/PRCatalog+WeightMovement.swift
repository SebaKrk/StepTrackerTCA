//
//  PRCatalog+WeightMovement.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import Foundation

extension PRCatalog {

    /// Explicit primary movement for ambiguous bridges; catalog order is not a contract.
    private static let primaryMovementId: [ExerciseType: String] = [
        .deadlift: "deadlift"
    ]

    /// Weight-scored movement bridged to an exercise type; nil when the bridge is missing or ambiguous.
    public static func weightMovement(for type: ExerciseType) -> PRMovement? {
        if let pinnedId = primaryMovementId[type] {
            return movement(id: pinnedId)
        }
        let matches = movements.filter {
            $0.scoreType == .weight && $0.exerciseType == type
        }
        return matches.count == 1 ? matches.first : nil
    }
}
