//
//  BaselineStatistics.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import Foundation

/// A user's norm for one signal, with how much it usually moves.
///
/// The average alone cannot say whether today is unusual: five milliseconds of
/// HRV is noise for one person and a real shift for another. The deviation is
/// what turns a difference into "how unusual is this for you".
public struct BaselineStatistics: Equatable, Sendable {

    /// Average over the baseline days.
    public let mean: Double

    /// How far a typical day sits from the average.
    public let standardDeviation: Double

    /// How many days with data the baseline was built from.
    public let dayCount: Int

    /// Builds the statistics from one value per day.
    ///
    /// - Parameter dailyValues: One reading per day with data
    /// - Returns: `nil` when there are no values to describe
    public init?(dailyValues: [Double]) {
        guard !dailyValues.isEmpty else { return nil }

        let count = Double(dailyValues.count)
        let mean = dailyValues.reduce(0, +) / count

        // Sample deviation: the baseline is a sample of the user's days, not all of them.
        let variance = dailyValues.count > 1
            ? dailyValues.reduce(0) { $0 + ($1 - mean) * ($1 - mean) } / (count - 1)
            : 0

        self.mean = mean
        self.standardDeviation = variance.squareRoot()
        self.dayCount = dailyValues.count
    }
}
