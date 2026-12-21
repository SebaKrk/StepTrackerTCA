//
//  NightVitalsSnapshot+Preview.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 21/12/2026.
//

import Foundation
import SharedModels

/// Sample readings for previews, one per situation the colours tell apart.
extension NightVitalsSnapshot {

    /// Every vital sign inside its typical range, saturation included at 99 %.
    static var previewWithinRange: NightVitalsSnapshot {
        NightVitalsSnapshot(readings: [
            previewReading(.respiratoryRate, [15.1, 15.6, 14.9, 15.4, 15.8, 15.2, 14.9, 15.5, 16.0, 15.3, 15.6, 15.1, 15.9, 15.4], range: 14.8...16.1),
            previewReading(.oxygenSaturation, [97, 96, 97, 98, 97, 96, 97, 97, 98, 96, 97, 97, 98, 99], range: 96...100),
            previewReading(.wristTemperature, [36.0, 35.9, 36.1, 36.2, 35.8, 36.0, 36.1, 35.9, 36.2, 36.0, 35.8, 36.1, 36.0, 36.0], range: 35.7...36.3)
        ])
    }

    /// Breathing in range, saturation below and temperature above its typical range.
    static var previewMixed: NightVitalsSnapshot {
        NightVitalsSnapshot(readings: [
            previewReading(.respiratoryRate, [15.1, 15.6, 14.9, 15.4, 15.8, 15.2, 14.9, 15.5, 16.0, 15.3, 15.6, 15.1, 15.9, 15.4], range: 14.8...16.1),
            previewReading(.oxygenSaturation, [97, 96, 97, 98, 97, 96, 97, 97, 98, 96, 97, 97, 96, 94], range: 96...100),
            previewReading(.wristTemperature, [36.0, 35.9, 36.1, 36.2, 35.8, 36.0, 36.1, 35.9, 36.2, 36.0, 35.8, 36.1, 36.0, 36.8], range: 35.7...36.3)
        ])
    }

    /// Breathing above, saturation below and temperature below their typical ranges.
    static var previewOutsideRange: NightVitalsSnapshot {
        NightVitalsSnapshot(readings: [
            previewReading(.respiratoryRate, [15.1, 15.6, 14.9, 15.4, 15.8, 15.2, 14.9, 15.5, 16.0, 15.3, 15.6, 15.1, 15.9, 17.2], range: 14.8...16.1),
            previewReading(.oxygenSaturation, [97, 96, 97, 98, 97, 96, 97, 97, 98, 96, 97, 97, 96, 94], range: 96...100),
            previewReading(.wristTemperature, [36.0, 35.9, 36.1, 36.2, 35.8, 36.0, 36.1, 35.9, 36.2, 36.0, 35.8, 36.1, 36.0, 35.2], range: 35.7...36.3)
        ])
    }

    /// Too few nights to know a typical range yet.
    static var previewLearning: NightVitalsSnapshot {
        NightVitalsSnapshot(readings: [
            previewReading(.respiratoryRate, [15.2, 15.5, 15.0, 15.4, 15.3], range: nil),
            previewReading(.oxygenSaturation, [97, 96, 98, 97, 97], range: nil),
            previewReading(.wristTemperature, [36.0, 35.9, 36.1, 36.0, 35.9], range: nil)
        ])
    }

    /// The watch recorded no saturation last night.
    static var previewMissingReading: NightVitalsSnapshot {
        NightVitalsSnapshot(readings: [
            previewReading(.respiratoryRate, [15.1, 15.6, 14.9, 15.4, 15.8, 15.2, 14.9, 15.5, 16.0, 15.3, 15.6, 15.1, 15.9, 15.4], range: 14.8...16.1),
            NightVitalReading(type: .oxygenSaturation, value: nil, typicalRange: 96...100),
            previewReading(.wristTemperature, [36.0, 35.9, 36.1, 36.2, 35.8, 36.0, 36.1, 35.9, 36.2, 36.0, 35.8, 36.1, 36.0, 35.2], range: 35.7...36.3)
        ])
    }

    /// A reading whose last night is the last of the values, each night one day before the next.
    private static func previewReading(
        _ type: NightVitalType,
        _ values: [Double],
        range: ClosedRange<Double>?
    ) -> NightVitalReading {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        let nights = values.enumerated().compactMap { index, value in
            calendar.date(byAdding: .day, value: index + 1 - values.count, to: today)
                .map { NightVitalNight(date: $0, value: value) }
        }

        return NightVitalReading(type: type, value: values.last, typicalRange: range, nights: nights)
    }
}
