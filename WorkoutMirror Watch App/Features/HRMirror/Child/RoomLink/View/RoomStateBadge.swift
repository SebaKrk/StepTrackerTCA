//
//  RoomStateBadge.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import SwiftUI

/// Class symbol above the heart-rate unit telling how the link to the room stands; absent when no class was joined.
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
            case .idle, .rejected, .needsNickname:
                EmptyView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: store.phase)
    }

    // MARK: - Implementation

    /// How a badge appears, leaves, or gives way to another.
    private var badgeTransition: AnyTransition {
        .opacity.combined(with: .scale(scale: 0.8))
    }

    /// Shown while the Watch looks for the iPad: the class symbol breathes.
    private var searchingBadge: some View {
        classSymbol
            .foregroundStyle(.yellow)
            .symbolEffect(.pulse, options: .repeat(.continuous))
            .accessibilityLabel(Text(String(localized: "Searching for room…")))
    }

    /// Shown while the iPad takes the readings.
    private var connectedBadge: some View {
        classSymbol
            .foregroundStyle(.green)
            .accessibilityLabel(Text(String(localized: "Connected")))
    }

    /// Shown once the search was given up: struck through and orange, like the "iPhone out of range" mark.
    private var connectionLostBadge: some View {
        classSymbol
            .foregroundStyle(.orange)
            .overlay {
                strikeThrough
            }
            .accessibilityLabel(Text(String(localized: "Connection lost")))
    }

    /// The class symbol every badge is drawn with.
    private var classSymbol: some View {
        Image(systemName: "person.3")
            .font(.caption2.weight(.semibold))
    }

    /// Diagonal line across the symbol, with a dark edge so it reads over the figures.
    private var strikeThrough: some View {
        Capsule()
            .fill(.orange)
            .frame(width: 1.5, height: 16)
            .padding(.horizontal, 1)
            .background(.black, in: Capsule())
            .rotationEffect(.degrees(-50))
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

#Preview("Connected") {
    RoomStateBadge(store: Store(initialState: {
        var state = RoomLinkFeature.State(joinCode: "1234")
        state.phase = .connected
        return state
    }()) { RoomLinkFeature() })
}

#Preview("Connection lost") {
    RoomStateBadge(store: Store(initialState: {
        var state = RoomLinkFeature.State(joinCode: "1234")
        state.phase = .connectionLost
        return state
    }()) { RoomLinkFeature() })
}
