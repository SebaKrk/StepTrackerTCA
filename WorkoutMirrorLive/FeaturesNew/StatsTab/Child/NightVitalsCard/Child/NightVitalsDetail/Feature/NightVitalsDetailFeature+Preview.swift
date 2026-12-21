//
//  NightVitalsDetailFeature+Preview.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 21/12/2026.
//

import ComposableArchitecture
import SharedModels
import SwiftUI

/// A detail state for previews.
extension NightVitalsDetailFeature.State {

    /// A state that shows the snapshot on a background washed in the given readiness colour.
    static func preview(_ snapshot: NightVitalsSnapshot, readiness: Color) -> Self {
        // Previews only: the readiness card normally writes this shared colour.
        @Shared(.inMemory(.readinessLevelColor)) var shared = Color.gray
        $shared.withLock { $0 = readiness }

        return Self(snapshot: snapshot)
    }
}
