//
//  NightVitalType+HealthKit.swift
//  HealthHub
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

@preconcurrency import HealthKit
import SharedModels

extension NightVitalType {

    /// HealthKit types the permission sheet for night vitals asks to read.
    static var readTypes: Set<HKObjectType> {
        Set(allCases.map { $0.quantityType as HKObjectType })
    }

    /// The HealthKit type this vital sign is stored under.
    var quantityType: HKQuantityType {
        switch self {
        case .respiratoryRate: return HKQuantityType(.respiratoryRate)
        case .oxygenSaturation: return HKQuantityType(.oxygenSaturation)
        case .wristTemperature: return HKQuantityType(.appleSleepingWristTemperature)
        }
    }

    /// One sample's value in the unit the card shows: breaths per minute, percent or degrees Celsius.
    func value(of sample: HKQuantitySample) -> Double {
        switch self {
        case .respiratoryRate:
            return sample.quantity.doubleValue(for: .count().unitDivided(by: .minute()))
        case .oxygenSaturation:
            // HealthKit stores a fraction, where 1.0 is 100 %.
            return sample.quantity.doubleValue(for: .percent()) * 100
        case .wristTemperature:
            return sample.quantity.doubleValue(for: .degreeCelsius())
        }
    }
}
