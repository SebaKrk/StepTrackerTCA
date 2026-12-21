//
//  NightVitalsDetailView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import ComposableArchitecture
import SharedModels
import SwiftUI

struct NightVitalsDetailView: View {

    // MARK: - Properties

    /// The store that drives the screen.
    @Bindable var store: StoreOf<NightVitalsDetailFeature>

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                sections
                contextNote
            }
            .padding()
        }
        .background(readinessGradient)
        .navigationTitle(String(localized: "Night vitals", bundle: .main))
    }

    // MARK: - SubViews

    /// One section per vital sign that was recorded.
    private var sections: some View {
        ForEach(store.snapshot.measured) { reading in
            NightVitalSectionView(selectedDate: $store.rawSelectedDate, reading: reading)
        }
    }

    /// A wash of today's readiness colour, as on the other detail screens.
    private var readinessGradient: LinearGradient {
        LinearGradient(
            colors: [store.color.opacity(0.25), .clear],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    /// Says the screen is context only, so it is not mistaken for a part of the score.
    private var contextNote: some View {
        Text(String(localized: "Compared with your own nights, not a medical assessment. Not part of your readiness score.", bundle: .main))
            .font(.caption)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
            .fixedSize(horizontal: false, vertical: true)
    }

}

// MARK: - Preview

#Preview("All within range, readiness very high") {
    NavigationStack {
        NightVitalsDetailView(
            store: Store(initialState: .preview(.previewWithinRange, readiness: .green)) {
                NightVitalsDetailFeature()
            }
        )
    }
}

#Preview("Two outside range, readiness high") {
    NavigationStack {
        NightVitalsDetailView(
            store: Store(initialState: .preview(.previewMixed, readiness: .mint)) {
                NightVitalsDetailFeature()
            }
        )
    }
}

#Preview("All outside range, readiness typical") {
    NavigationStack {
        NightVitalsDetailView(
            store: Store(initialState: .preview(.previewOutsideRange, readiness: .yellow)) {
                NightVitalsDetailFeature()
            }
        )
    }
}

#Preview("Learning typical range, readiness low") {
    NavigationStack {
        NightVitalsDetailView(
            store: Store(initialState: .preview(.previewLearning, readiness: .orange)) {
                NightVitalsDetailFeature()
            }
        )
    }
}

#Preview("Missing reading, readiness very low") {
    NavigationStack {
        NightVitalsDetailView(
            store: Store(initialState: .preview(.previewMissingReading, readiness: .red)) {
                NightVitalsDetailFeature()
            }
        )
    }
}
