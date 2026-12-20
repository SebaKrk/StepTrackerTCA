//
//  HealthMetricHistoryClient.swift
//  HealthHub
//
//  Created by Sebastian Sciuba on 10/01/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// Supplies a health metric's chart history, read the same way as the card's value.
@DependencyClient
public struct HealthMetricHistoryClient: Sendable {

    /// Reads one chart point per day that has a measurement, oldest first.
    ///
    /// A day without a measurement is left out rather than filled with an older value.
    ///
    /// - Parameters:
    ///   - metricType: Which metric to read (resting heart rate, HRV, sleep, activity)
    ///   - days: How many days the chart spans
    /// - Returns: The points, without gaps filled in
    public var fetchHistory: @Sendable (_ metricType: HealthMetricType, _ days: Int) async throws -> [HistoricalDataPoint]
}

// MARK: - Dependency Registration

public extension DependencyValues {
    var healthMetricHistoryClient: HealthMetricHistoryClient {
        get { self[HealthMetricHistoryClientKey.self] }
        set { self[HealthMetricHistoryClientKey.self] = newValue }
    }
}

// MARK: - Dependency Key

public enum HealthMetricHistoryClientKey: DependencyKey {

    /// Reads the history from HealthKit through the same measurements the cards use.
    public static let liveValue = HealthMetricHistoryClient(
        fetchHistory: { metricType, days in
            try await MetricHistoryReader().fetch(metricType, days: days)
        }
    )

    /// Fails a test that reads history without overriding it.
    public static let testValue = HealthMetricHistoryClient()
}

public extension HealthMetricHistoryClient {

    /// Random sample points for previews.
    static let mock = HealthMetricHistoryClient(
        fetchHistory: { metricType, days in
            // Sample values per metric, one point per past day; today is skipped.
            let calendar = Calendar.current

            return (1...days).compactMap { daysAgo in
                guard let date = calendar.date(byAdding: .day, value: -daysAgo, to: Date()) else {
                    return nil
                }
                
                let mockValue: Double
                switch metricType {
                case .rhr:
                    mockValue = Double.random(in: 50...70) // bpm
                case .hrv:
                    mockValue = Double.random(in: 30...80) // ms
                case .sleep:
                    mockValue = Double.random(in: 6.0...9.0) // hours
                case .activity:
                    mockValue = Double.random(in: 200...600) // kcal
                }
                
                return HistoricalDataPoint(date: date, value: mockValue)
            }.reversed()
        }
    )
}
