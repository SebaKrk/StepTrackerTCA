//
//  StartWorkoutButton.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 22/12/2026.
//

import SwiftUI

/// Round start button, shaped like the pause button of a running workout.
struct StartWorkoutButton: View {

    // MARK: - Properties

    /// Whether the workout can start.
    let isEnabled: Bool

    /// Called when the button is tapped.
    let onStart: () -> Void

    // MARK: - Body

    var body: some View {
        Button {
            onStart()
        } label: {
            playIcon
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityLabel(title)
        .animation(.snappy, value: isEnabled)
    }

    // MARK: - Implementation

    /// Play symbol on a glass circle, pink once the workout can start.
    private var playIcon: some View {
        Image(systemName: "play.fill")
            .font(.system(size: 32))
            .foregroundStyle(isEnabled ? Color.white : Color.secondary)
            .frame(width: Self.diameter, height: Self.diameter)
            .glassEffect(glass, in: .circle)
            .contentShape(.circle)
    }

    /// Glass of the circle; it reacts to touch only when the button works.
    private var glass: Glass {
        isEnabled ? .regular.tint(.pink).interactive() : .regular
    }

    /// VoiceOver label of the button.
    private let title = String(localized: "Start", bundle: .main)

    /// Diameter of the circle.
    static let diameter: CGFloat = 80
}

// MARK: - Preview

#Preview("Start workout", traits: .sizeThatFitsLayout) {
    HStack(spacing: 24) {
        StartWorkoutButton(isEnabled: true, onStart: {})
        StartWorkoutButton(isEnabled: false, onStart: {})
    }
    .padding()
}
