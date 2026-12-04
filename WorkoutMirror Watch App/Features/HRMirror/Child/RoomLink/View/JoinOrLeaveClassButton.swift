//
//  JoinOrLeaveClassButton.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import SwiftUI

/// Controls-page circle with its name underneath: joins a class when none is on, leaves it otherwise.
@ViewAction(for: RoomLinkFeature.self)
struct JoinOrLeaveClassButton: View {

    // MARK: - Properties

    /// Store of the room link.
    @Bindable var store: StoreOf<RoomLinkFeature>

    // MARK: - View

    var body: some View {
        ZStack {
            if store.canJoin {
                joinClassButton
                    .transition(.opacity)
            } else if store.isJoinRequested {
                leaveClassButton
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: store.phase)
    }

    // MARK: - Implementation

    /// Opens the code entry.
    private var joinClassButton: some View {
        VStack {
            Button {
                send(.joinClassTapped)
            } label: {
                joinClassIcon
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .controlSize(.regular)
            joinClassLabel
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(String(localized: "Join class"))
    }

    /// Says goodbye to the room and closes the link.
    private var leaveClassButton: some View {
        VStack {
            Button {
                send(.leaveClassTapped)
            } label: {
                leaveClassIcon
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .controlSize(.regular)
            leaveClassLabel
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(String(localized: "Leave class"))
    }

    /// Symbol of a class, sized like the pause and stop symbols beside it.
    private var joinClassIcon: some View {
        Image(systemName: "person.3.fill")
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(.green)
    }

    /// Short name under the join circle.
    private var joinClassLabel: some View {
        Text(String(localized: "Join"))
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.green)
    }

    /// Symbol of walking out, sized like the pause and stop symbols beside it.
    private var leaveClassIcon: some View {
        Image(systemName: "rectangle.portrait.and.arrow.right")
            .font(.system(size: 20, weight: .semibold))
            .foregroundStyle(.orange)
    }

    /// Short name under the leave circle.
    private var leaveClassLabel: some View {
        Text(String(localized: "Leave"))
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.orange)
    }
}

// MARK: - Preview

#Preview {
    JoinOrLeaveClassButton(store: Store(initialState: RoomLinkFeature.State()) {
        RoomLinkFeature()
    })
}
