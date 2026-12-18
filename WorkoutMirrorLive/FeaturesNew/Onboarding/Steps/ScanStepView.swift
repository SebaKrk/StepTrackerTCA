//
//  ScanStepView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import SwiftUI

/// Third screen of the onboarding: the board photo that becomes a journal entry, shown on a sample entry.
struct ScanStepView: View {

    // MARK: - Properties

    /// Called when the back arrow is tapped.
    let onBack: () -> Void

    /// Called when the continue button is tapped.
    let onNext: () -> Void

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                ScanSampleView()

                OnboardingHeadlineView(
                    eyebrow: eyebrowText,
                    title: titleText,
                    message: messageText,
                    tip: nil
                )
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 24)
            .frame(maxWidth: OnboardingLayout.maxContentWidth)
        }
        .safeAreaBar(edge: .top) {
            OnboardingTopBarView(step: .scan, onBack: onBack)
        }
        .safeAreaBar(edge: .bottom) {
            OnboardingBottomBarView(title: continueTitle, onTap: onNext)
        }
        .background(OnboardingBackgroundView())
    }

    // MARK: - Text

    /// Label that says when the scan helps.
    private var eyebrowText: String {
        String(localized: "During training")
    }

    /// Title of the screen.
    private var titleText: String {
        String(localized: "A photo of the board. A finished entry.")
    }

    /// Repeats the consent promise from the website, so nobody expects the photo to leave the phone unasked.
    private var messageText: String {
        String(localized: "Take a photo of the workout board and AI reads the movements, weights and rounds. The photo is sent only after you agree.")
    }

    /// Label of the button that opens the next screen.
    private var continueTitle: String {
        String(localized: "Continue")
    }
}

// MARK: - Preview

#Preview {
    ScanStepView(onBack: {}, onNext: {})
        .preferredColorScheme(.dark)
}
