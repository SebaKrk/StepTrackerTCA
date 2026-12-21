//
//  NightVitalsClientKey.swift
//  HealthHub
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import ComposableArchitecture
import SharedModels

/// Registers `NightVitalsClient` with the dependency system.
public enum NightVitalsClientKey: DependencyKey {

    /// Reads from HealthKit, Apple Health sources only.
    public static let liveValue = NightVitalsClient(
        needsAccessRequest: { try await NightVitalsAccess().needsRequest() },
        requestAccess: { await NightVitalsAccess().request() },
        fetch: { try await NightVitalsReader().read() }
    )

    /// Fails a test that reads night vitals without overriding them.
    public static let testValue = NightVitalsClient()

    /// Sample readings for previews.
    public static let previewValue = NightVitalsClient(
        needsAccessRequest: { false },
        requestAccess: {},
        fetch: {
            .ready(
                NightVitalsSnapshot(
                    readings: [
                        NightVitalReading(type: .respiratoryRate, value: 15.2, typicalRange: 14.3...15.9),
                        NightVitalReading(type: .oxygenSaturation, value: 94, typicalRange: 95...99),
                        NightVitalReading(type: .wristTemperature, value: 35.5, typicalRange: nil)
                    ]
                )
            )
        }
    )
}
