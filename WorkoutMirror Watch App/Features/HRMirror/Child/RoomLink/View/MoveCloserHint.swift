//
//  MoveCloserHint.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 06/12/2026.
//

import SwiftUI

/// Asks the athlete to move closer to the coach's iPad while the Watch cannot reach it.
struct MoveCloserHint: View {

    // MARK: - View

    var body: some View {
        capsule
            .accessibilityElement(children: .combine)
    }

    // MARK: - Implementation

    /// The symbol and the message on a dark capsule, readable over any page of the workout.
    private var capsule: some View {
        HStack(spacing: 4) {
            icon
            message
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.black.opacity(0.85), in: .capsule)
    }

    /// The class symbol, the same one the room badge uses.
    private var icon: some View {
        Image(systemName: "person.3")
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.yellow)
    }

    /// What to do, shrunk before it is cut on the smallest cases.
    private var message: some View {
        Text(String(localized: "Move closer to the tablet"))
            .font(.caption2.weight(.semibold))
            .foregroundStyle(.yellow)
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.leading)
    }
}

// MARK: - Preview

#Preview {
    MoveCloserHint()
}
