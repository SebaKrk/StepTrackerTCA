//
//  WrongCodeView.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import SwiftUI

/// Tells the wearer the room refused the code; the workout behind it keeps running.
struct WrongCodeView: View {

    // MARK: - Properties

    /// Called when the wearer wants to type the code again.
    let onEnterAgain: () -> Void

    /// Called when the wearer gives up on the class.
    let onTrainAlone: () -> Void

    // MARK: - View

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                warningIcon
                title
                message
                enterAgainButton
                trainAloneButton
            }
        }
    }

    // MARK: - Implementation

    /// Decorative mark above the title.
    private var warningIcon: some View {
        Image(systemName: "xmark.circle.fill")
            .font(.title3)
            .foregroundStyle(.orange)
            .accessibilityHidden(true)
    }

    /// What went wrong.
    private var title: some View {
        Text(String(localized: "Wrong code"))
            .font(.headline)
            .multilineTextAlignment(.center)
    }

    /// Where the right code is.
    private var message: some View {
        Text(String(localized: "Check the code on the coach's screen."))
            .font(.caption)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
    }

    /// Primary action: type the code again.
    private var enterAgainButton: some View {
        Button {
            onEnterAgain()
        } label: {
            Text(String(localized: "Enter again"))
                .frame(maxWidth: .infinity)
        }
        .tint(.green)
        .padding(.top, 8)
    }

    /// Secondary action: carry on without the class.
    private var trainAloneButton: some View {
        Button {
            onTrainAlone()
        } label: {
            Text(String(localized: "Train alone"))
                .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Preview

#Preview {
    WrongCodeView(onEnterAgain: {}, onTrainAlone: {})
}
