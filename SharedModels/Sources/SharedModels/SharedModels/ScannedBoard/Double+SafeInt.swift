//
//  Double+SafeInt.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 28/11/2026.
//

import Foundation

extension Double {

    /// Largest magnitude a scanned number may take; real boards never come near it.
    private static let safeIntLimit = 1_000_000.0

    /// Rounded value clamped to ±1_000_000, NaN becomes 0; unlike `Int(_:)` it never traps.
    var safeInt: Int {
        guard !isNaN else { return 0 }
        return Int(min(max(rounded(), -Self.safeIntLimit), Self.safeIntLimit))
    }
}
