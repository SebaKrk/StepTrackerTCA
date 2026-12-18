//
//  OnboardingHeadlineView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import SwiftUI

/// The text block of an onboarding screen: a small label, the title, one paragraph and an optional tip.
struct OnboardingHeadlineView: View {

    // MARK: - Properties

    /// Small uppercase label above the title, already localized; `nil` shows nothing.
    let eyebrow: String?

    /// The promise of the screen, already localized.
    let title: String

    /// One paragraph that explains the title, already localized.
    let message: String

    /// A smaller extra line under the paragraph, already localized; `nil` shows nothing.
    let tip: String?

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            eyebrowView
            titleView
            messageView
            tipView
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - SubView

    /// The label that says when the screen's feature helps.
    @ViewBuilder
    private var eyebrowView: some View {
        if let eyebrow {
            Text(eyebrow)
                .font(.footnote.weight(.bold))
                .tracking(1.5)
                .textCase(.uppercase)
                .foregroundStyle(OnboardingAccent.color)
        }
    }

    /// The large title.
    private var titleView: some View {
        Text(title)
            .font(.largeTitle.weight(.bold))
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// The paragraph under the title.
    private var messageView: some View {
        Text(message)
            .font(.body)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// The smaller line under the paragraph.
    @ViewBuilder
    private var tipView: some View {
        if let tip {
            Text(tip)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Preview

#Preview {
    OnboardingHeadlineView(
        eyebrow: "Every morning",
        title: "Your readiness",
        message: "A score from 0 to 100 from your sleep, resting heart rate, HRV and activity.",
        tip: "The longer you wear your Watch, the more accurate it gets."
    )
    .padding()
    .background(Color.black)
}
