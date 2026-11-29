//
//  HeartRateTrace.swift
//  SharedModels
//
//  Created by Sebastian Ściuba
//

import Foundation

/// Entry point for the hop-by-hop trace of single heart-rate readings; does nothing unless verbose logs are on.
public enum HeartRateTrace {

    /// Records one reading, or one event on its way, at one stage; the switch is checked before any `Task` is created.
    public static func record(
        stage: String,
        bpm: Double? = nil,
        at date: Date = Date(),
        seq: Int? = nil,
        detail: @autoclosure () -> String? = nil
    ) {
        guard WorkoutLogStore.isVerboseEnabled else { return }
        let text = detail()
        Task { await WorkoutFileLogger.shared.logHRTrace(stage: stage, bpm: bpm, at: date, seq: seq, detail: text) }
    }
}
