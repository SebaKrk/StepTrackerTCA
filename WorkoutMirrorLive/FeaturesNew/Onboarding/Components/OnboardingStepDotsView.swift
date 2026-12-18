//
//  OnboardingStepDotsView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import SwiftUI

/// A row of dots that shows which screen of the onboarding is open; the open one is a longer pill.
struct OnboardingStepDotsView: View {

    // MARK: - Properties

    /// Zero-based index of the screen that is open.
    let current: Int

    /// Number of screens in the flow.
    let total: Int

    // MARK: - Body

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { index in
                dot(isCurrent: index == current)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    // MARK: - SubView

    /// One dot, stretched into a pill in the accent colour when it stands for the open screen.
    private func dot(isCurrent: Bool) -> some View {
        Capsule()
            .fill(isCurrent ? OnboardingAccent.color : Color.white.opacity(0.25))
            .frame(width: isCurrent ? 24 : 6, height: 6)
    }

    // MARK: - Text

    /// Spoken position in the flow.
    private var accessibilityText: String {
        String(localized: "Step \(current + 1) of \(total)")
    }
}

// MARK: - Preview

#Preview {
    OnboardingStepDotsView(current: 1, total: 5)
        .padding()
        .background(Color.black)
}
