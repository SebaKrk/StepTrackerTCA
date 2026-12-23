//
//  HeartRateStatusBadge.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 23/12/2026.
//

import SwiftUI

/// Small mark on the picked source: a checkmark when it is ready, an exclamation mark when it is not.
struct HeartRateStatusBadge: View {

    // MARK: - Properties

    /// State the badge stands for.
    let status: HeartRateSourceStatus

    // MARK: - Body

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 20, weight: .bold))
            .symbolRenderingMode(.palette)
            .foregroundStyle(.black, color)
            .contentTransition(.symbolEffect(.replace))
            .accessibilityHidden(true)
    }

    // MARK: - Implementation

    /// Symbol that tells the state apart without relying on the colour.
    private var symbol: String {
        status.isWarning ? "exclamationmark.circle.fill" : "checkmark.circle.fill"
    }

    /// Fill of the circle behind the mark.
    private var color: Color {
        status.isWarning ? .orange : .green
    }
}

// MARK: - Preview

#Preview("Heart rate status", traits: .sizeThatFitsLayout) {
    HStack(spacing: 16) {
        HeartRateStatusBadge(status: .connected)
        HeartRateStatusBadge(status: .disconnected)
    }
    .padding()
}
