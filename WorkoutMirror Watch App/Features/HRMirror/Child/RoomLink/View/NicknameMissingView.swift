//
//  NicknameMissingView.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import SwiftUI

/// Tells the wearer to set a nickname on the iPhone before joining a class; the workout behind it keeps running.
struct NicknameMissingView: View {

    // MARK: - Properties

    /// Called when the wearer carries on without the class.
    let onTrainAlone: () -> Void

    // MARK: - View

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                personIcon
                title
                message
                trainAloneButton
            }
        }
    }

    // MARK: - Implementation

    /// Decorative mark above the title.
    private var personIcon: some View {
        Image(systemName: "person.crop.circle.badge.questionmark")
            .font(.title3)
            .foregroundStyle(.orange)
            .accessibilityHidden(true)
    }

    /// What is missing.
    private var title: some View {
        Text(String(localized: "No nickname"))
            .font(.headline)
            .multilineTextAlignment(.center)
    }

    /// Where to set it.
    private var message: some View {
        Text(String(localized: "Set your nickname in the iPhone app."))
            .font(.caption)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
    }

    /// Carry on without the class.
    private var trainAloneButton: some View {
        Button {
            onTrainAlone()
        } label: {
            Text(String(localized: "Train alone"))
                .frame(maxWidth: .infinity)
        }
        .padding(.top, 8)
    }
}

// MARK: - Preview

#Preview {
    NicknameMissingView(onTrainAlone: {})
}
