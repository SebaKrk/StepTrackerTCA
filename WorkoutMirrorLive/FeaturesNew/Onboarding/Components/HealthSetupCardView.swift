//
//  HealthSetupCardView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import SwiftUI

/// The one thing to do in the system Health sheet, so the score gets all the data it needs.
struct HealthSetupCardView: View {

    // MARK: - Body

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                headingView
                stepView
                explanationView
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .styledGroupBox(tint: OnboardingAccent.color)
    }

    // MARK: - SubView

    /// The small uppercase label of the card.
    private var headingView: some View {
        Text(headingText)
            .font(.footnote.weight(.bold))
            .tracking(1.2)
            .textCase(.uppercase)
            .foregroundStyle(OnboardingAccent.color)
    }

    /// The numbered instruction, worded like the button in the system sheet.
    private var stepView: some View {
        HStack(spacing: 12) {
            Text(verbatim: "1")
                .foregroundStyle(OnboardingAccent.color)
                .accessibilityHidden(true)

            Text(stepText)
                .foregroundStyle(.primary)
        }
        .font(.title3.weight(.bold))
    }

    /// Why the instruction matters.
    private var explanationView: some View {
        Text(explanationText)
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Text

    /// Heading of the card.
    private var headingText: String {
        String(localized: "Recommended setup")
    }

    /// The label of the button in the system sheet that the person should press.
    private var stepText: String {
        String(localized: "Select all")
    }

    /// Why pressing it matters.
    private var explanationText: String {
        String(localized: "Your score is measured against your own recent average, so selecting everything gives the best result.")
    }
}

// MARK: - Preview

#Preview {
    HealthSetupCardView()
        .padding()
        .background(Color.black)
}
