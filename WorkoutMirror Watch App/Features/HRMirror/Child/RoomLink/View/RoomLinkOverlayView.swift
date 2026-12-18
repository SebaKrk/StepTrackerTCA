//
//  RoomLinkOverlayView.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import SwiftUI

/// Room-link screens laid over the workout: the code entry, the refused-code question and the "move closer" hint.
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
            } else if store.phase == .needsNickname {
                nicknameMissingOverlay
                    .transition(.opacity)
            } else if store.showsMoveCloserHint {
                moveCloserHint
                    .transition(.opacity.combined(with: .scale(scale: 0.8, anchor: .top)))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: store.phase)
        .animation(.easeInOut(duration: 0.3), value: store.showsMoveCloserHint)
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

    /// The "move closer" hint at the top of the workout, which stays usable underneath.
    private var moveCloserHint: some View {
        MoveCloserHint()
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .allowsHitTesting(false)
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

    /// The "set a nickname on iPhone" screen on a black backdrop.
    private var nicknameMissingOverlay: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            NicknameMissingView(onTrainAlone: { send(.trainAloneTapped) })
        }
    }
}

// MARK: - Preview

#Preview("Move closer") {
    RoomLinkOverlayView(store: Store(initialState: {
        var state = RoomLinkFeature.State()
        state.phase = .searching
        state.isSearchRunningLong = true
        return state
    }()) { RoomLinkFeature() })
}

#Preview("No nickname") {
    RoomLinkOverlayView(store: Store(initialState: {
        var state = RoomLinkFeature.State()
        state.phase = .needsNickname
        return state
    }()) { RoomLinkFeature() })
}

#Preview("Wrong code") {
    RoomLinkOverlayView(store: Store(initialState: {
        var state = RoomLinkFeature.State()
        state.phase = .rejected
        return state
    }()) { RoomLinkFeature() })
}
