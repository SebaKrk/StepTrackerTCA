//
//  OnboardingTopBarView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import SwiftUI

/// The strip above every onboarding screen: the step dots in the middle and, when allowed, a back arrow and a skip button.
struct OnboardingTopBarView: View {

    // MARK: - Properties

    /// The screen that is open.
    let step: OnboardingFeature.State.Step

    /// Called when the back arrow is tapped; `nil` hides the arrow.
    let onBack: (() -> Void)?

    /// Called when the skip button is tapped; `nil` hides the button.
    var onSkip: (() -> Void)? = nil

    // MARK: - Body

    var body: some View {
        ZStack {
            OnboardingStepDotsView(
                current: step.rawValue,
                total: OnboardingFeature.State.Step.allCases.count
            )

            HStack {
                backButton
                Spacer()
                skipButton
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 44)
    }

    // MARK: - SubView

    /// The back arrow, or nothing on screens that cannot go back.
    @ViewBuilder
    private var backButton: some View {
        if let onBack {
            Button(action: onBack) {
                Image(systemName: "chevron.backward")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(backText)
        }
    }

    /// The skip button, or nothing on screens that cannot be skipped.
    @ViewBuilder
    private var skipButton: some View {
        if let onSkip {
            Button(skipText, action: onSkip)
                .font(.body.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .frame(minHeight: 44)
                .buttonStyle(.plain)
                .transition(.opacity)
        }
    }

    // MARK: - Text

    /// Spoken name of the back arrow.
    private var backText: String {
        String(localized: "Back")
    }

    /// Label of the skip button.
    private var skipText: String {
        String(localized: "Skip")
    }
}

// MARK: - Preview

#Preview {
    OnboardingTopBarView(step: .scan, onBack: {})
        .background(Color.black)
}

#Preview("Skip") {
    OnboardingTopBarView(step: .profile, onBack: nil, onSkip: {})
        .background(Color.black)
}
