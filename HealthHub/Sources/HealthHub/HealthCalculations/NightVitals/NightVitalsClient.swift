//
//  NightVitalsClient.swift
//  HealthHub
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// Supplies last night's respiratory rate, blood oxygen and wrist temperature; display only.
@DependencyClient
public struct NightVitalsClient: Sendable {

    /// Whether Health has not been asked for these types yet.
    public var needsAccessRequest: @Sendable () async throws -> Bool = { false }

    /// Shows the permission sheet for the night vitals.
    public var requestAccess: @Sendable () async -> Void

    /// Reads last night's vitals against the user's typical range.
    public var fetch: @Sendable () async throws -> NightVitalsOutcome
}

// MARK: - Dependency Registration

public extension DependencyValues {

    /// The client that supplies the night vitals.
    var nightVitalsClient: NightVitalsClient {
        get { self[NightVitalsClientKey.self] }
        set { self[NightVitalsClientKey.self] = newValue }
    }
}
