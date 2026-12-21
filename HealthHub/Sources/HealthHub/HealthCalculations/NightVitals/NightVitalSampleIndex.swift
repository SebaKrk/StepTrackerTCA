//
//  NightVitalSampleIndex.swift
//  HealthHub
//
//  Created by Sebastian Ściuba on 21/12/2026.
//

import Foundation
@preconcurrency import HealthKit

/// Samples ordered by start, so the ones that overlap a night are found without scanning them all.
struct NightVitalSampleIndex {

    // MARK: - Properties

    /// The samples, earliest start first.
    private let samples: [HKQuantitySample]

    /// The longest a single sample lasts; a sample that overlaps a night starts no earlier than that before it.
    private let longestDuration: TimeInterval

    // MARK: - Lifecycle

    /// Orders the samples once.
    init(_ samples: [HKQuantitySample]) {
        let ordered = samples.sorted { $0.startDate < $1.startDate }

        self.samples = ordered
        self.longestDuration = ordered
            .map { $0.endDate.timeIntervalSince($0.startDate) }
            .max() ?? 0
    }

    // MARK: - API

    /// The samples that start before the night ends and end after it begins.
    func samples(overlapping night: ClosedRange<Date>) -> [HKQuantitySample] {
        let earliestStart = night.lowerBound.addingTimeInterval(-longestDuration)

        let lower = firstIndex { $0.startDate >= earliestStart }
        let upper = firstIndex { $0.startDate > night.upperBound }

        guard lower < upper else { return [] }

        return samples[lower..<upper].filter { $0.endDate >= night.lowerBound }
    }

    // MARK: - Private Methods

    /// The first index whose sample satisfies the predicate; the samples must turn from `false` to `true` once.
    private func firstIndex(where predicate: (HKQuantitySample) -> Bool) -> Int {
        var low = 0
        var high = samples.count

        while low < high {
            let middle = (low + high) / 2

            if predicate(samples[middle]) {
                high = middle
            } else {
                low = middle + 1
            }
        }

        return low
    }
}
