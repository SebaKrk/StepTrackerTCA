//
//  ReadinessSampleView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import ComposableArchitecture
import SwiftUI

/// The real readiness card and metric tiles of the Stats tab, fed a fixed morning.
struct ReadinessSampleView: View {

    // MARK: - Properties

    /// Store of the readiness card; its reducer does nothing, so no data is read or saved. Built once for all instances.
    private static let readinessStore: StoreOf<TrainingReadinessFeature> = Store(initialState: .onboardingSample) {
        EmptyReducer()
    }

    /// Store of the four metric tiles, inert in the same way.
    private static let tilesStore: StoreOf<HealthMetricSummaryCardFeature> = Store(initialState: .onboardingSample) {
        EmptyReducer()
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 12) {
            TrainingReadinessView(store: Self.readinessStore)
            HealthMetricSummaryCardView(store: Self.tilesStore)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Preview

#Preview {
    ReadinessSampleView()
        .padding()
        .preferredColorScheme(.dark)
}
