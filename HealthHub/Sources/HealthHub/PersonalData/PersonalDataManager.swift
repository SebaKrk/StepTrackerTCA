//
//  PersonalDataManager.swift
//  HealthHub
//
//  Created by Sebastian Sciuba on 22/09/2025.
//

import Foundation
import SharedModels

/// A protocol defining methods for retrieving personal health data from HealthKit.
///
/// `PersonalDataManager` provides a standardized interface for accessing various types
/// of personal health information stored in Apple's HealthKit framework. This includes
/// both characteristic data (unchanging personal attributes) and quantity measurements
/// (physical metrics that can vary over time).
///
/// ## Overview
/// The protocol separates personal health data into two categories:
/// - **Characteristics**: Unchanging personal attributes like age and biological sex
/// - **Measurements**: Physical metrics that can change over time, such as height, weight, and heart rate
///
/// ## Usage
/// Implement this protocol to create a service that can fetch personal health data
/// for user profile management, fitness calculations, or health tracking features.
///
/// ```swift
/// let personalData = DefaultPersonalDataManager()
///
/// // Get user's age for HR max calculations
/// if let age = try await personalData.getAge() {
///     let maxHR = 220 - age
/// }
///
/// // Get latest weight measurement
/// if let weightData = try await personalData.getWeight() {
///     print("Current weight: \(weightData.value) kg")
/// }
/// ```
public protocol PersonalDataManager: Sendable {
    
    // MARK: - Characteristics
    
    /// Retrieves the user's age calculated from their date of birth.
    ///
    /// This method fetches the date of birth from HealthKit characteristics and
    /// calculates the current age in years.
    ///
    /// - Returns: The user's age in years, or `nil` if date of birth is not available
    /// - Throws: HealthKit errors if data access fails
    func getAge() async throws -> Int?

    /// Retrieves the user's date of birth directly from HealthKit characteristics.
    ///
    /// Use this when you need to compute age at a specific historical date (e.g.,
    /// for time-stable HR zone calculations on past workouts), rather than the
    /// current age provided by `getAge()`.
    ///
    /// - Returns: The user's birth date, or `nil` if not set in Health app
    /// - Throws: HealthKit errors if data access fails
    func getBirthDate() async throws -> Date?
    
    /// Retrieves the user's biological sex from HealthKit.
    ///
    /// This method fetches the biological sex characteristic and returns it as a
    /// `BiologicalSex` enum value representing the user's biological sex.
    ///
    /// - Returns: A `BiologicalSex` enum value (.male, .female, .notSet, .unknown),
    ///           or `nil` if data is not available or access is denied
    /// - Throws: HealthKit errors if data access fails or permission is not granted
    ///
    /// ## Available Values:
    /// - `.male` - Male biological sex
    /// - `.female` - Female biological sex
    /// - `.notSet` - User hasn't set biological sex in Health app
    /// - `.unknown` - Biological sex is unknown or unspecified
    func getBiologicalSex() async throws -> BiologicalSex?
    
    // MARK: - Body Metrics
    
    /// Retrieves the user's most recent height measurement.
    ///
    /// This method fetches the latest height measurement from HealthKit quantity samples.
    /// The value is returned in centimeters for consistent UI display.
    ///
    /// - Returns: A `HealthKitData` object containing the height measurement in centimeters,
    ///           or `nil` if no height data is available
    /// - Throws: HealthKit errors if data access fails
    func getHeight() async throws -> HealthKitData?
    
    /// Retrieves weight for a specific date, with fallback to nearest previous measurement.
    ///
    /// Used for calculating metrics (like METs) for historical workouts where
    /// the weight from the workout date should be used, not current weight.
    ///
    /// Priority:
    /// 1. Weight from the same day as the date
    /// 2. Most recent weight BEFORE that date
    /// 3. nil if no weight data exists
    ///
    /// - Parameter date: The target date (typically workout.startDate)
    /// - Returns: A `HealthKitData` object containing weight in kilograms,
    ///           or `nil` if no weight data is available
    /// - Throws: HealthKit errors if data access fails
    func getWeight(for date: Date) async throws -> HealthKitData?
    
    /// Retrieves the user's average weight measurement from specified time period.
    ///
    /// This method fetches body mass measurements from HealthKit and calculates the average
    /// over the specified number of days. Defaults to the most recent day if no parameter provided.
    ///
    /// - Parameter days: Number of days to look back for averaging (default: 30)
    /// - Returns: A `HealthKitData` object containing the weight measurement in kilograms,
    ///           or `nil` if no weight data is available
    /// - Throws: HealthKit errors if data access fails
    func getWeight(days: Int) async throws -> HealthKitData?
    
    // MARK: - General Heart Rate
    
    /// Retrieves resting heart rate for a specific date, with fallback to nearest previous measurement.
    ///
    /// Used for calculating hrTSS for historical workouts where
    /// the resting HR from the workout date should be used.
    ///
    /// Priority:
    /// 1. Resting HR from the same day (morning window 00:00 - 11:00)
    /// 2. Most recent resting HR BEFORE that date
    /// 3. nil if no data exists
    ///
    /// - Parameter date: The target date (typically workout.startDate)
    /// - Returns: A `HealthKitData` object containing resting HR in bpm,
    ///           or `nil` if no data is available
    /// - Throws: HealthKit errors if data access fails
    func getRestingHeartRate(for date: Date) async throws -> HealthKitData?
    
    /// Retrieves the user's average resting heart rate from specified time period.
    ///
    /// This method fetches resting heart rate measurements from HealthKit and calculates
    /// the average over the specified number of days. Typically measured automatically
    /// by Apple Watch during periods of rest.
    ///
    /// - Parameter days: Number of days to look back for averaging (default: 7)
    /// - Returns: A `HealthKitData` object containing the resting heart rate in beats per minute,
    ///           or `nil` if no resting heart rate data is available
    /// - Throws: HealthKit errors if data access fails
    func getRestingHeartRate(days: Int) async throws -> HealthKitData?
    
    /// Retrieves the user's average heart rate variability from specified time period.
    ///
    /// HRV measures the variation in time between heartbeats, indicating autonomic nervous
    /// system balance. Higher HRV generally suggests better recovery and readiness.
    ///
    /// - Parameter days: Number of days to look back for averaging (default: 7)
    /// - Returns: A `HealthKitData` object containing HRV in milliseconds,
    ///           or `nil` if no HRV data is available
    /// - Throws: HealthKit errors if data access fails
    func getHeartRateVariability(days: Int) async throws -> HealthKitData?
    
    // MARK: - General Activity
    
    /// Retrieves the user's active energy burned from specified time period.
    ///
    /// This method fetches active energy expenditure data from HealthKit, which represents
    /// calories burned through physical activity (excluding basal metabolic rate).
    /// Used to assess training load and its impact on recovery.
    ///
    /// - Parameter days: Number of days to look back for calculation (default: 1)
    /// - Returns: A `HealthKitData` object containing active energy in kilocalories,
    ///           or `nil` if no activity data is available
    /// - Throws: HealthKit errors if data access fails
    func getActiveEnergyBurned(days: Int) async throws -> HealthKitData?
    
    // MARK: - Training Readiness Specific
    
    /// Retrieves the resting heart rate recorded within a window.
    ///
    /// Takes the most recent reading in the window. Readiness passes the night
    /// plus a short grace period, because the Watch writes the daily value once
    /// it has processed the night rather than at the moment of waking.
    ///
    /// - Parameter window: Range to read the measurement from
    /// - Returns: A `HealthKitData` object containing RHR in bpm, or `nil` if unavailable
    /// - Throws: HealthKit errors if data access fails
    func getRestingHeartRate(in window: ClosedRange<Date>) async throws -> HealthKitData?

    /// Retrieves the resting heart rate baseline across the given windows.
    ///
    /// Only windows with a reading contribute, so a missing day lowers the sample
    /// count rather than the mean.
    ///
    /// - Parameters:
    ///   - windows: One range per day to describe, newest first
    ///   - count: How many windows with data are enough; extras are a reserve the
    ///     baseline falls back on when recent ones are empty
    /// - Returns: Mean and deviation of RHR in bpm, or `nil` if unavailable
    /// - Throws: HealthKit errors if data access fails
    func getRestingHeartRateBaseline(
        in windows: [ClosedRange<Date>],
        takingFirst count: Int
    ) async throws -> BaselineStatistics?

    /// Retrieves average heart rate variability within a window.
    ///
    /// Averages every sample in the range, so readiness passes the night window
    /// exactly — HRV is only meaningful measured at rest.
    ///
    /// - Parameter window: Range to average samples over
    /// - Returns: A `HealthKitData` object containing HRV in milliseconds, or `nil` if unavailable
    /// - Throws: HealthKit errors if data access fails
    func getHRV(in window: ClosedRange<Date>) async throws -> HealthKitData?

    /// Retrieves the heart rate variability baseline across the given windows.
    ///
    /// - Parameters:
    ///   - windows: One range per night to describe, newest first
    ///   - count: How many windows with data are enough; extras are a reserve the
    ///     baseline falls back on when recent ones are empty
    /// - Returns: Mean and deviation of nightly HRV in milliseconds, or `nil` if unavailable
    /// - Throws: HealthKit errors if data access fails
    func getHRVBaseline(
        in windows: [ClosedRange<Date>],
        takingFirst count: Int
    ) async throws -> BaselineStatistics?

    /// Retrieves total active energy burned within a window.
    ///
    /// - Parameter window: Range to sum energy over
    /// - Returns: A `HealthKitData` object containing active energy in kcal, or `nil` if unavailable
    /// - Throws: HealthKit errors if data access fails
    func getActiveEnergy(in window: ClosedRange<Date>) async throws -> HealthKitData?

    /// Retrieves average daily active energy across the given windows.
    ///
    /// - Parameters:
    ///   - windows: One range per day to average over, newest first
    ///   - count: How many windows with data are enough; extras are a reserve the
    ///     averaging falls back on when recent ones are empty
    /// - Returns: A `HealthKitData` object containing average daily energy in kcal, or `nil` if unavailable
    /// - Throws: HealthKit errors if data access fails
    func getAverageActiveEnergy(
        in windows: [ClosedRange<Date>],
        takingFirst count: Int
    ) async throws -> HealthKitData?
    
    /// Returns the span that heart rate samples cover inside a window.
    ///
    /// Tells "the Watch was not worn" apart from "the Watch was worn and the user
    /// did not sleep" — sleep samples alone cannot, because both look like no
    /// sleep at all. Also shows where a recording stopped, which is how a Watch
    /// that ran out of battery mid-night is recognised.
    ///
    /// - Parameter window: Range to look in
    /// - Returns: How much of the window is covered, or `nil` when nothing was recorded
    /// - Throws: HealthKit errors if data access fails
    func heartRateCoverage(in window: ClosedRange<Date>) async throws -> HeartRateCoverage?

    /// DEBUG: Lists all RHR measurements from the last 7 days
    func debugListAllRHR() async throws
}
