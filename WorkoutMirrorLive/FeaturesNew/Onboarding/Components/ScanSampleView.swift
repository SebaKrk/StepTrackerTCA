//
//  ScanSampleView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import SharedModels
import SwiftUI

/// The plan view of a scanned workout, exactly as the app draws it, built from a fixed sample.
struct ScanSampleView: View {

    // MARK: - Properties

    /// The sample workout that the board photo would have produced.
    private let session = TrainingSession.onboardingSample

    // MARK: - Body

    var body: some View {
        WorkoutDetailContent(
            session: session,
            isWarmupExpanded: .constant(false),
            isCooldownExpanded: .constant(false)
        )
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Preview

#Preview {
    ScanSampleView()
        .padding()
        .preferredColorScheme(.dark)
}
