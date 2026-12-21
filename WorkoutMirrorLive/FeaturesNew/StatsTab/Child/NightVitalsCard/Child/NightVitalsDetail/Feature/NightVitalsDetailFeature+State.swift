//
//  NightVitalsDetailFeature+State.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels
import SwiftUI

/// Implementation of `NightVitalsDetailFeature` state
extension NightVitalsDetailFeature {

    @ObservableState
    struct State: Equatable {

        // MARK: - Properties

        /// The readings the card showed when it was tapped.
        let snapshot: NightVitalsSnapshot

        /// The colour of today's readiness level, shared so every screen washes its background alike.
        @Shared(.inMemory(.readinessLevelColor))
        var color: Color = .gray

        /// The night picked by dragging over a chart, shared by all the charts.
        var rawSelectedDate: Date?
    }

}
