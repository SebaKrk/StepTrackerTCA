//
//  OnboardingBottomBarView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import SwiftUI

/// The one button at the bottom of every onboarding screen, always in the same place.
struct OnboardingBottomBarView: View {

    // MARK: - Properties

    /// Label of the button, already localized.
    let title: String

    /// Small line under the button, already localized; `nil` shows nothing.
    var footnote: String? = nil

    /// Whether a spinner is shown next to the label and the button is locked.
    var isLoading: Bool = false

    /// Whether the button can be tapped.
    var isEnabled: Bool = true

    /// Called when the button is tapped.
    let onTap: () -> Void

    // MARK: - Body

    var body: some View {
        VStack(spacing: 10) {
            actionButton
            footnoteView
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .frame(maxWidth: OnboardingLayout.maxContentWidth)
        .frame(maxWidth: .infinity)
        .animation(.default, value: isLoading)
        .animation(.default, value: isEnabled)
    }

    // MARK: - SubView

    /// The accent-coloured capsule that moves the flow forward.
    private var actionButton: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Text(title)
                    .fontWeight(.bold)

                if isLoading {
                    ProgressView()
                }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        .tint(OnboardingAccent.color)
        .disabled(!isEnabled || isLoading)
        .shadow(color: OnboardingAccent.color.opacity(isEnabled && !isLoading ? 0.35 : 0), radius: 16, y: 6)
    }

    /// The optional reassurance under the button.
    @ViewBuilder
    private var footnoteView: some View {
        if let footnote {
            Text(footnote)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Preview

#Preview {
    OnboardingBottomBarView(title: "Continue", footnote: "It takes less than a minute.", onTap: {})
        .background(Color.black)
}
