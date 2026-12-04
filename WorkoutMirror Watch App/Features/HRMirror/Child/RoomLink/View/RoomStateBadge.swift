//
//  RoomStateBadge.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import SwiftUI

/// Small mark on the heart-rate page telling how the link to the room stands; absent when no class was joined.
struct RoomStateBadge: View {

    // MARK: - Properties

    /// Store of the room link; observed here so the heart-rate page itself never redraws for it.
    let store: StoreOf<RoomLinkFeature>

    // MARK: - View

    var body: some View {
        ZStack {
            switch store.phase {
            case .searching:
                searchingBadge
                    .transition(badgeTransition)
            case .connected:
                connectedBadge
                    .transition(badgeTransition)
            case .connectionLost:
                connectionLostBadge
                    .transition(badgeTransition)
            case .idle, .rejected:
                EmptyView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: store.phase)
    }

    // MARK: - Implementation

    /// How a badge appears, leaves, or gives way to another.
    private var badgeTransition: AnyTransition {
        .opacity.combined(with: .scale(scale: 0.9))
    }

    /// Shown while the Watch looks for the iPad.
    private var searchingBadge: some View {
        badge(
            title: String(localized: "Searching for room…"),
            systemImage: "antenna.radiowaves.left.and.right",
            color: .yellow
        )
    }

    /// Shown while the iPad takes the readings.
    private var connectedBadge: some View {
        badge(
            title: String(localized: "Connected"),
            systemImage: "checkmark.circle.fill",
            color: .green
        )
    }

    /// Shown once the search was given up.
    private var connectionLostBadge: some View {
        badge(
            title: String(localized: "Connection lost"),
            systemImage: "wifi.slash",
            color: .orange
        )
    }

    /// Shared look of every badge.
    private func badge(title: String, systemImage: String, color: Color) -> some View {
        HStack(spacing: 3) {
            Image(systemName: systemImage)
            Text(title)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .font(.caption2.weight(.semibold))
        .foregroundStyle(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 2)
        .background(color.opacity(0.18), in: Capsule())
        .padding(.top, 4)
    }
}

// MARK: - Preview

#Preview("Searching") {
    RoomStateBadge(store: Store(initialState: {
        var state = RoomLinkFeature.State(joinCode: "1234")
        state.phase = .searching
        return state
    }()) { RoomLinkFeature() })
}
