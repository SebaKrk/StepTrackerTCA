//
//  NightVitalType+Display.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import Foundation
import SharedModels

/// How the app words a vital sign.
extension NightVitalType {

    /// The vital sign's full name.
    var title: String {
        switch self {
        case .respiratoryRate:
            return String(localized: "Respiratory rate", bundle: .main)
        case .oxygenSaturation:
            return String(localized: "Blood oxygen", bundle: .main)
        case .wristTemperature:
            return String(localized: "Wrist temperature", bundle: .main)
        }
    }
}
