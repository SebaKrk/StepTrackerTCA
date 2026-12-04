//
//  RoomLinkOverlayView.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import SwiftUI

/// Full-screen room-link screens laid over the workout: the code entry and the refused-code question.
@ViewAction(for: RoomLinkFeature.self)
struct RoomLinkOverlayView: View {

    // MARK: - Properties

    /// Store of the room link.
    @Bindable var store: StoreOf<RoomLinkFeature>

    // MARK: - View

    var body: some View {
        ZStack {
            if let codeEntryStore = store.scope(state: \.codeEntry, action: \.codeEntry.presented) {
                codeEntryOverlay(codeEntryStore)
                    .transition(.opacity)
            } else if store.phase == .rejected {
                wrongCodeOverlay
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: store.phase)
        .animation(.easeInOut(duration: 0.3), value: store.codeEntry == nil)
    }

    // MARK: - Implementation

    /// The code entry on a black backdrop, like the other overlays of the workout.
    private func codeEntryOverlay(_ codeEntryStore: StoreOf<CodeEntryFeature>) -> some View {
        ZStack {
            Color.black.ignoresSafeArea()
            CodeEntryView(store: codeEntryStore)
        }
    }

    /// The refused-code question on a black backdrop.
    private var wrongCodeOverlay: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            WrongCodeView(
                onEnterAgain: { send(.enterAgainTapped) },
                onTrainAlone: { send(.trainAloneTapped) }
            )
        }
    }
}

// MARK: - Preview

#Preview("Wrong code") {
    RoomLinkOverlayView(store: Store(initialState: {
        var state = RoomLinkFeature.State()
        state.phase = .rejected
        return state
    }()) { RoomLinkFeature() })
}
