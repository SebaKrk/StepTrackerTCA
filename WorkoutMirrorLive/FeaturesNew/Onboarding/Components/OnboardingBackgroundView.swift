//
//  OnboardingBackgroundView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import SwiftUI

/// Black background with a faint glow of the accent at the top, behind every onboarding screen.
struct OnboardingBackgroundView: View {

    // MARK: - Body

    var body: some View {
        glowView
            .background(Color.black)
            .ignoresSafeArea()
    }

    // MARK: - SubView

    /// The accent fading out from the top edge.
    private var glowView: some View {
        RadialGradient(
            colors: [OnboardingAccent.color.opacity(0.22), .clear],
            center: .top,
            startRadius: 0,
            endRadius: 420
        )
    }
}

// MARK: - Preview

#Preview {
    OnboardingBackgroundView()
}
