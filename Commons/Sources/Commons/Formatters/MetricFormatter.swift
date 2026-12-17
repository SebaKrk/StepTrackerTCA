//
//  MetricFormatter.swift
//  StepTrackerTCA
//
//  Created by Sebastian Sciuba on 23/05/2025.
//

import Foundation

public struct MetricFormatter {
    public static let workoutEnergy: Measurement<UnitEnergy>.FormatStyle =
        .measurement(width: .abbreviated, usage: .workout, numberFormatStyle: .number.precision(.fractionLength(0)))
    
    public static let heartRate: FloatingPointFormatStyle<Double> = 
        .number.precision(.fractionLength(0))

    /// One decimal place in the user's locale: "7,5" in Polish, "7.5" in English.
    public static let oneDecimal: FloatingPointFormatStyle<Double> =
        .number.precision(.fractionLength(1)).grouping(.never)

    /// Two decimal places in the user's locale.
    public static let twoDecimals: FloatingPointFormatStyle<Double> =
        .number.precision(.fractionLength(2)).grouping(.never)

    /// Up to one decimal place: "80" stays whole, "82,5" keeps its fraction.
    public static let upToOneDecimal: FloatingPointFormatStyle<Double> =
        .number.precision(.fractionLength(0...1)).grouping(.never)
}
