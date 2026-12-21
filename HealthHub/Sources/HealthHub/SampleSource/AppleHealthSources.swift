//
//  AppleHealthSources.swift
//  HealthHub
//
//  Created by Sebastian Ściuba.
//

@preconcurrency import HealthKit

/// Decides which HealthKit sources the readiness and night vitals measurements trust.
///
/// A third-party app can write the same types the watch does, with other values for
/// the same day. Measurements that must mean one thing read only what Apple Health
/// itself recorded.
enum AppleHealthSources {

    // MARK: - Properties

    /// Bundle identifier prefix shared by the watch and phone sources of Apple Health.
    private static let bundlePrefix = "com.apple.health"

    /// Quantity types read only from Apple's own sources.
    static let restrictedQuantityTypes: Set<HKQuantityType> = [
        HKQuantityType(.restingHeartRate),
        HKQuantityType(.heartRateVariabilitySDNN),
        HKQuantityType(.respiratoryRate),
        HKQuantityType(.oxygenSaturation),
        HKQuantityType(.appleSleepingWristTemperature)
    ]

    // MARK: - API

    /// Whether a watch or phone source of Apple Health wrote the sample, rather than a third-party app.
    ///
    /// Matching is by bundle identifier prefix and case-sensitive, so a manual entry made in the Health app is not assumed to match.
    ///
    /// - Parameter sample: The sample to check
    /// - Returns: `true` for a sample recorded by the watch or the phone's own source
    static func accepts(_ sample: HKSample) -> Bool {
        sample.sourceRevision.source.bundleIdentifier.hasPrefix(bundlePrefix)
    }
}
