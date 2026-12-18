//
//  HealthStepView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import SwiftUI

/// Fourth screen of the onboarding: why the app asks for Health access, shown right before the system sheet.
struct HealthStepView: View {

    // MARK: - Properties

    /// Whether the system permission request is open right now.
    let isRequesting: Bool

    /// Called when the continue button is tapped.
    let onContinue: () -> Void

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                HealthSetupCardView()

                OnboardingHeadlineView(
                    eyebrow: eyebrowText,
                    title: titleText,
                    message: messageText,
                    tip: tipText
                )
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 24)
            .frame(maxWidth: OnboardingLayout.maxContentWidth)
        }
        .safeAreaBar(edge: .top) {
            OnboardingTopBarView(step: .health, onBack: nil)
        }
        .safeAreaBar(edge: .bottom) {
            OnboardingBottomBarView(title: continueTitle, isLoading: isRequesting, onTap: onContinue)
        }
        .background(OnboardingBackgroundView())
    }

    // MARK: - Text

    /// Label with the name of Apple's app.
    private var eyebrowText: String {
        String(localized: "Health")
    }

    /// Title of the screen.
    private var titleText: String {
        String(localized: "Connect to the Health app")
    }

    /// What the app reads from Health and what it saves back.
    private var messageText: String {
        String(localized: "The app reads your heart rate, HRV, sleep and workouts from Health to work out your morning readiness, and saves your finished workouts back.")
    }

    /// Repeats the promise from the website, so the screen and the system sheet say the same thing.
    private var tipText: String {
        String(localized: "Your data stays in Health. No ads. You can change this at any time in the Health app.")
    }

    /// Label of the button that opens the system sheet.
    private var continueTitle: String {
        String(localized: "Continue")
    }
}

// MARK: - Preview

#Preview {
    HealthStepView(isRequesting: false, onContinue: {})
        .preferredColorScheme(.dark)
}
