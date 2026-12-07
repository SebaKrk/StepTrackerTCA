//
//  PercentLadderClient.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels

// MARK: - Client

/// Single entry point for converting a block's prescribed percentages to kilograms.
struct PercentLadderClient: Sendable {

    /// One ladder per movement of the block that prescribes percentages, measured against the stored records.
    var ladders: @Sendable (WorkoutSessionNew) async -> [PercentLadder]
}

// MARK: - DependencyValues

extension DependencyValues {
    var percentLadderClient: PercentLadderClient {
        get { self[PercentLadderClientKey.self] }
        set { self[PercentLadderClientKey.self] = newValue }
    }
}

// MARK: - DependencyKey

private enum PercentLadderClientKey: DependencyKey {

    static let liveValue: PercentLadderClient = {
        @Dependency(\.prEntryClient) var prEntryClient

        return PercentLadderClient(
            ladders: { workout in
                // A failed read still shows the percentages, just without kilograms.
                let entries = (try? await prEntryClient.fetchAll()) ?? []
                return PercentLadderBuilder.ladders(for: workout, entries: entries)
            }
        )
    }()

    static var testValue: PercentLadderClient {
        PercentLadderClient(
            ladders: unimplemented("PercentLadderClient.ladders", placeholder: [])
        )
    }
}
