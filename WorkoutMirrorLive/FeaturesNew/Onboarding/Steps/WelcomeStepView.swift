//
//  WelcomeStepView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import SwiftUI

/// First screen of the onboarding: the logo, the promise and one sentence about what the app does.
struct WelcomeStepView: View {

    // MARK: - Properties

    /// Called when the continue button is tapped.
    let onNext: () -> Void

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                logoView
                textsView
            }
            .padding(.horizontal, 24)
            .padding(.top, 40)
            .padding(.bottom, 24)
            .frame(maxWidth: OnboardingLayout.maxContentWidth)
        }
        .safeAreaBar(edge: .top) {
            OnboardingTopBarView(step: .welcome, onBack: nil)
        }
        .safeAreaBar(edge: .bottom) {
            OnboardingBottomBarView(title: continueTitle, onTap: onNext)
        }
        .background(OnboardingBackgroundView())
    }

    // MARK: - SubView

    /// The app icon with a soft glow in the accent colour.
    private var logoView: some View {
        Image("OnboardingLogo")
            .resizable()
            .scaledToFit()
            .frame(width: 112, height: 112)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .shadow(color: OnboardingAccent.color.opacity(0.45), radius: 24)
            .accessibilityHidden(true)
    }

    /// The app name, the promise and the sentence that explains it.
    private var textsView: some View {
        VStack(spacing: 12) {
            Text(verbatim: "MyFitnessJournal")
                .font(.title2.weight(.bold))

            Text(titleText)
                .font(.title.weight(.bold))
                .foregroundStyle(OnboardingAccent.color)

            Text(messageText)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Text

    /// The promise under the app name.
    private var titleText: String {
        String(localized: "Your fitness journal, always at hand.")
    }

    /// One sentence on what the app does.
    private var messageText: String {
        String(localized: "A photo of the workout board becomes an entry. Heart rate, readiness and volume fill themselves in.")
    }

    /// Label of the button that opens the next screen.
    private var continueTitle: String {
        String(localized: "Continue")
    }
}

// MARK: - Preview

#Preview {
    WelcomeStepView(onNext: {})
        .preferredColorScheme(.dark)
}
