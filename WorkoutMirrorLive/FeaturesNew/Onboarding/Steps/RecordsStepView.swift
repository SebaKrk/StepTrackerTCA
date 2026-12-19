//
//  RecordsStepView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 19/12/2026.
//

import SwiftUI

/// Fourth screen of the onboarding: a reminder to enter the records the person already knows, shown on a sample PR Board card.
struct RecordsStepView: View {

    // MARK: - Properties

    /// Called when the back arrow is tapped.
    let onBack: () -> Void

    /// Called when the continue button is tapped.
    let onNext: () -> Void

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                RecordsSampleView()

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
            OnboardingTopBarView(step: .records, onBack: onBack)
        }
        .safeAreaBar(edge: .bottom) {
            OnboardingBottomBarView(title: continueTitle, onTap: onNext)
        }
        .background(OnboardingBackgroundView())
    }

    // MARK: - Text

    /// Label that names the topic of the screen.
    private var eyebrowText: String {
        String(localized: "Records")
    }

    /// Title of the screen.
    private var titleText: String {
        String(localized: "You know your records. Enter them.")
    }

    /// Why entering real records matters: the "New record?" card then compares with them, not with a first entry.
    private var messageText: String {
        String(localized: "Enter the records you already know. After a workout, the “New record?” card compares your result with your real record, not with the first entry.")
    }

    /// Says where the first records go and that the app handles the rest.
    private var tipText: String {
        String(localized: "Take care of entering the first records (Stats → Exercises → trophy). We’ll handle the rest.")
    }

    /// Label of the button that opens the next screen.
    private var continueTitle: String {
        String(localized: "Continue")
    }
}

// MARK: - Preview

#Preview {
    RecordsStepView(onBack: {}, onNext: {})
        .preferredColorScheme(.dark)
}
