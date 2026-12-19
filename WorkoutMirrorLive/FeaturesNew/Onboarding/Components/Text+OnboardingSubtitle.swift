//
//  Text+OnboardingSubtitle.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 19/12/2026.
//

import SwiftUI

extension Text {

    /// The soft paragraph under an onboarding title, the same on every screen.
    func onboardingSubtitle() -> some View {
        font(.subheadline)
            .foregroundStyle(.secondary)
    }
}
