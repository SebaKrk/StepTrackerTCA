//
//  TrainingSession+OnboardingSample.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import Foundation
import SharedModels

extension TrainingSession {

    /// One block with rounds and weights, so the scan screen shows what a board photo turns into; built once so its ids stay stable.
    static let onboardingSample = TrainingSession(
        date: .now,
        title: "5 Rounds For Time",
        activity: .crossTraining,
        location: .indoor,
        warmUp: nil,
        workouts: [
            WorkoutSessionNew(
                name: "WOD 1",
                type: .forTime,
                timeCap: 12,
                rounds: 5,
                exercises: [
                    ExerciseSession(type: .hangPowerClean, target: .reps(10), weight: .init(men: 60, women: 40), info: nil),
                    ExerciseSession(type: .thrusters, target: .reps(10), weight: .init(men: 43, women: 30), info: nil),
                    ExerciseSession(type: .wallWalks, target: .reps(5), weight: nil, info: nil)
                ]
            )
        ],
        coolDown: nil
    )
}
