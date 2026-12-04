//
//  GlassIconButton.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import SwiftUI

/// A round glass icon with its name underneath, the same shape the iPhone's activity picker uses.
struct GlassIconButton: View {

    // MARK: - Properties

    /// SF Symbol shown inside the circle.
    let systemImage: String

    /// Name shown under the circle.
    let title: String

    /// Diameter of the circle in points.
    let diameter: CGFloat

    /// Called when the button is tapped.
    let onTap: () -> Void

    // MARK: - View

    var body: some View {
        Button {
            onTap()
        } label: {
            VStack(spacing: 4) {
                icon
                name
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
    }

    // MARK: - Implementation

    /// The symbol on its glass circle.
    private var icon: some View {
        Image(systemName: systemImage)
            .font(.system(size: diameter * 0.4, weight: .medium))
            .foregroundStyle(.primary)
            .frame(width: diameter, height: diameter)
            .glassEffect(.regular.interactive(true), in: .capsule)
    }

    /// The name, shrunk before it is cut on the smallest cases.
    private var name: some View {
        Text(title)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .multilineTextAlignment(.center)
    }
}

// MARK: - Preview

#Preview {
    GlassIconButton(systemImage: "figure.run", title: "Start workout", diameter: 56) {}
}
