//
//  NightVitalsAccess.swift
//  HealthHub
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import ComposableArchitecture
@preconcurrency import HealthKit
import SharedModels

/// Asks Health for read access to the night vitals, apart from the main permission sheet.
struct NightVitalsAccess {

    // MARK: - Dependency

    /// The shared HealthKit store.
    @Dependency(\.healthStore) var healthStore

    // MARK: - API

    /// Whether the sheet is still unanswered; granted and denied both read as answered.
    func needsRequest() async throws -> Bool {
        let status = try await healthStore.statusForAuthorizationRequest(
            toShare: [],
            read: NightVitalType.readTypes
        )

        return status == .shouldRequest
    }

    /// Shows the permission sheet for the night vitals.
    func request() async {
        try? await healthStore.requestAuthorization(
            toShare: [],
            read: NightVitalType.readTypes
        )
    }
}
