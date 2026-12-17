//
//  SessionState.swift
//  MyFitnessJournal
//
//  Created by Sebastian Sciuba on 27/08/2025.
//

import Foundation

enum SessionState {

    /// Watch-primary mode pre-countdown — iPhone is waiting for Apple Watch to start
    /// the mirrored HKWorkoutSession. Transitions to `.countdown` when
    /// `TrainingManager.mirroredSessionStartedStream` emits. The "Rozpoczynam na Apple
    /// Watch" screen is rendered by `CountDownView` in its waiting phase.
    case waitingForWatch

    case countdown

    case session

    case summary

    /// Watch-primary post-end state (IOS-00098-E). The Watch — as the primary session
    /// owner — shows the immediate summary; iPhone only confirms the workout ended and
    /// points the user to History for results entry. Replaces the old `.summary` flow
    /// with its 10s `.workoutSaved` timeout + 40-attempt HealthKit poll.
    case finishedOnWatch

    var title: String {
        switch self {
        case .waitingForWatch: return String(localized: "Waiting for Apple Watch", bundle: .main)
        case .countdown: return String(localized: "Countdown", bundle: .main)
        case .session: return String(localized: "Workout", bundle: .main)
        case .summary: return String(localized: "Summary", bundle: .main)
        case .finishedOnWatch: return String(localized: "Workout Ended", bundle: .main)
        }
    }

}
