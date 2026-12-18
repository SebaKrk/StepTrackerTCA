//
//  TrainingReadinessResult+Sample.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import SharedModels

extension TrainingReadinessResult {

    /// A good morning with all four signals present, shared by the mock client and the onboarding; computed so each read is stamped now.
    static var sample: TrainingReadinessResult {
        TrainingReadinessResult(
            overallScore: 75,
            components: TrainingReadinessComponents(
                restingHeartRate: TrainingComponentScore(
                    score: 5,
                    currentValue: 56.0,
                    baselineValue: 58.5,
                    unit: HealthMetricType.rhr.unit,
                    minScore: HealthMetricType.rhr.minScore,
                    maxScore: HealthMetricType.rhr.maxScore
                ),
                heartRateVariability: TrainingComponentScore(
                    score: 12,
                    currentValue: 95.0,
                    baselineValue: 85.0,
                    unit: HealthMetricType.hrv.unit,
                    minScore: HealthMetricType.hrv.minScore,
                    maxScore: HealthMetricType.hrv.maxScore
                ),
                sleepQuality: TrainingComponentScore(
                    score: 10,
                    currentValue: 7.5,
                    baselineValue: 7.0,
                    unit: HealthMetricType.sleep.unit,
                    minScore: HealthMetricType.sleep.minScore,
                    maxScore: HealthMetricType.sleep.maxScore
                ),
                previousDayLoad: TrainingComponentScore(
                    score: -2,
                    currentValue: 750.0,
                    baselineValue: 650.0,
                    unit: HealthMetricType.activity.unit,
                    minScore: HealthMetricType.activity.minScore,
                    maxScore: HealthMetricType.activity.maxScore
                )
            ),
            isReliable: true
        )
    }
}
