//
//  NightVitalsOutcome.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import Foundation

/// What reading last night's vitals came back with.
public enum NightVitalsOutcome: Equatable, Sendable {

    /// The night has not closed yet, so there is no last night to read.
    case awaitingSleepData

    /// None of the three vital signs was recorded last night.
    case noData

    /// At least one vital sign was recorded.
    case ready(NightVitalsSnapshot)
}
