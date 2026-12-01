//
//  ReadinessOutcome.swift
//  SharedModels
//
//  Created by Sebastian Sciuba on 08/11/2026.
//

import Foundation

/// What a readiness calculation produced, including the reasons it produced nothing.
///
/// Replaces inferring the situation from how many components came back `nil`:
/// "the night is not over yet" and "HealthKit access was denied" are different
/// answers, and only one of them is the user's problem to fix.
public enum ReadinessOutcome: Sendable, Equatable {

    /// A score was calculated for the day.
    case ready(TrainingReadinessResult)

    /// The night is still open, so scoring it would mean scoring half a night.
    ///
    /// Carries the components the night does not gate: the day has no score yet,
    /// but resting heart rate and yesterday's load are already known.
    ///
    /// - Parameters:
    ///   - expectedBy: When a result should become available, if known.
    ///   - components: The components measurable before the night closes.
    case awaitingSleepData(expectedBy: Date?, components: TrainingReadinessComponents)

    /// Too few components were available to score the day.
    case insufficientData

    /// HealthKit returned nothing and the permission sheet has not been answered.
    case accessDenied

    /// The calculated result, or `nil` when the day could not be scored.
    public var result: TrainingReadinessResult? {
        guard case let .ready(result) = self else { return nil }
        return result
    }
}
