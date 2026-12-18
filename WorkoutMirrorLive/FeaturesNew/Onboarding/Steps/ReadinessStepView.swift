//
//  ReadinessStepView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import SwiftUI

/// Second screen of the onboarding: the morning readiness score, shown on a sample card.
struct ReadinessStepView: View {

    // MARK: - Properties

    /// Called when the back arrow is tapped.
    let onBack: () -> Void

    /// Called when the continue button is tapped.
    let onNext: () -> Void

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                ReadinessSampleView()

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
            OnboardingTopBarView(step: .readiness, onBack: onBack)
        }
        .safeAreaBar(edge: .bottom) {
            OnboardingBottomBarView(title: continueTitle, onTap: onNext)
        }
        .background(OnboardingBackgroundView())
    }

    // MARK: - Text

    /// Label that says when the score helps.
    private var eyebrowText: String {
        String(localized: "Every morning")
    }

    /// Title of the screen.
    private var titleText: String {
        String(localized: "Your readiness")
    }

    /// What the score is made of and what it tells.
    private var messageText: String {
        String(localized: "A single number from 0 to 100, calculated from your resting heart rate, HRV, sleep and activity. It shows whether to push or back off.")
    }

    /// Readiness needs a few days of data, so the screen says where it gets better.
    private var tipText: String {
        String(localized: "The longer you wear your Watch, the more accurate it gets.")
    }

    /// Label of the button that opens the next screen.
    private var continueTitle: String {
        String(localized: "Continue")
    }
}

// MARK: - Preview

#Preview {
    ReadinessStepView(onBack: {}, onNext: {})
        .preferredColorScheme(.dark)
}
