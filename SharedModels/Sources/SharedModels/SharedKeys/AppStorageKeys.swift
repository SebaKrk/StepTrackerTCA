//
//  AppStorageKeys.swift
//  SharedModels
//
//  Created by Sebastian Sciuba on 14/10/2025.
//

import Foundation

/// Centralized storage keys for AppStorage and UserDefaults.
///
/// This enum provides type-safe string keys for persistent storage,
/// eliminating hardcoded strings and reducing typos across the codebase.
///
/// ## Usage
/// ```swift
/// // In SharedKeys.swift
/// static var subscriptionTier: Self {
///     appStorage(AppStorageKeys.subscriptionTier).default(.basic)
/// }
/// ```
public enum AppStorageKeys {
    
    // MARK: - User Preferences
    
    /// Storage key for user's subscription tier (basic, premium, pro)
    public static let subscriptionTier = "userSubscriptionTier"
    
    /// Storage key for user's readiness level - color
    public static let readinessLevelColor = "readinessLevelColor"

    /// Storage key for the user's manual order of Team groups, as `[String]` of group ids top to bottom.
    public static let teamGroupOrder = "teamGroupOrder"

    /// Storage key for the user's consent to send plans to the AI service.
    public static let aiProcessingConsent = "aiProcessingConsent"

    /// Storage key for the user's choice to record workout logs in release builds.
    public static let workoutLogRecording = "workoutLogRecording"

    /// Storage key for the user's choice to trace every heart-rate reading in the workout logs.
    public static let workoutLogVerbose = "workoutLogVerbose"

    /// Storage key for the user's choice to keep plan scans in release builds.
    public static let planScanRecording = "planScanRecording"

    /// Storage key for the last picked workout type, as a `WorkoutType.storageKey` value.
    public static let lastWorkoutType = "lastWorkoutType"

    /// Storage key for the last picked heart-rate source, as a `DeviceOption.storageKey` value.
    public static let lastHeartRateDevice = "lastHeartRateDevice"

}
