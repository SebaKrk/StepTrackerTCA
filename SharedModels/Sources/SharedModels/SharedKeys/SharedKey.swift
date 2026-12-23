//
//  SharedKeys.swift
//  HealthHub
//
//  Created by Sebastian Sciuba on 22/09/2025.
//

import Foundation

extension String {
    
    /// Subscription tier storage key
    public static var subscriptionTier: String {
        AppStorageKeys.subscriptionTier
    }
    
    /// Readiness level color
    public static var readinessLevelColor: String {
        AppStorageKeys.readinessLevelColor
    }

    /// Manual order of Team groups, top to bottom
    public static var teamGroupOrder: String {
        AppStorageKeys.teamGroupOrder
    }

    /// Consent to send plans to the AI service
    public static var aiProcessingConsent: String {
        AppStorageKeys.aiProcessingConsent
    }

    /// Choice to record workout logs in release builds
    public static var workoutLogRecording: String {
        AppStorageKeys.workoutLogRecording
    }

    /// Choice to trace every heart-rate reading in the workout logs
    public static var workoutLogVerbose: String {
        AppStorageKeys.workoutLogVerbose
    }

    /// Choice to keep plan scans in release builds
    public static var planScanRecording: String {
        AppStorageKeys.planScanRecording
    }

    /// Last picked workout type
    public static var lastWorkoutType: String {
        AppStorageKeys.lastWorkoutType
    }

    /// Last picked heart-rate source
    public static var lastHeartRateDevice: String {
        AppStorageKeys.lastHeartRateDevice
    }

}
