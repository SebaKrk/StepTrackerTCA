//
//  OnboardingView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 14/11/2026.
//

import ComposableArchitecture
import SwiftUI

@ViewAction(for: OnboardingFeature.self)
struct OnboardingView: View {

    // MARK: - Properties

    /// The store that drives the onboarding flow.
    @Bindable var store: StoreOf<OnboardingFeature>

    // MARK: - Body

    var body: some View {
        ZStack {
            currentStepView
        }
        .animation(.default, value: store.step)
        .interactiveDismissDisabled(true)
        .preferredColorScheme(.dark)
        .tint(OnboardingAccent.color)
    }

    // MARK: - SubView

    /// The screen that matches the current step.
    @ViewBuilder
    private var currentStepView: some View {
        switch store.step {
        case .welcome:
            WelcomeStepView(onNext: { send(.nextTapped) })
                .transition(.opacity)

        case .readiness:
            ReadinessStepView(
                onBack: { send(.backTapped) },
                onNext: { send(.nextTapped) }
            )
            .transition(.opacity)

        case .scan:
            ScanStepView(
                onBack: { send(.backTapped) },
                onNext: { send(.nextTapped) }
            )
            .transition(.opacity)

        case .records:
            RecordsStepView(
                onBack: { send(.backTapped) },
                onNext: { send(.nextTapped) }
            )
            .transition(.opacity)

        case .health:
            HealthStepView(
                isRequesting: store.isRequestingHealth,
                onContinue: { send(.healthContinueTapped) }
            )
            .transition(.opacity)

        case .profile:
            ProfileStepView(
                name: $store.name,
                surname: $store.surname,
                nickname: $store.nickname,
                focus: $store.focus,
                isSaving: store.isSaving,
                canContinue: store.canContinue,
                onContinue: { send(.continueTapped) },
                onSkip: { send(.skipTapped) }
            )
            .transition(.opacity)
        }
    }
}

// MARK: - Preview

#Preview("Welcome") {
    OnboardingView(
        store: Store(initialState: OnboardingFeature.State()) {
            OnboardingFeature()
        }
    )
}

#Preview("Readiness") {
    var state = OnboardingFeature.State()
    state.step = .readiness

    return OnboardingView(
        store: Store(initialState: state) {
            OnboardingFeature()
        }
    )
}

#Preview("Scan") {
    var state = OnboardingFeature.State()
    state.step = .scan

    return OnboardingView(
        store: Store(initialState: state) {
            OnboardingFeature()
        }
    )
}

#Preview("Records") {
    var state = OnboardingFeature.State()
    state.step = .records

    return OnboardingView(
        store: Store(initialState: state) {
            OnboardingFeature()
        }
    )
}

#Preview("Health") {
    var state = OnboardingFeature.State()
    state.step = .health

    return OnboardingView(
        store: Store(initialState: state) {
            OnboardingFeature()
        }
    )
}

#Preview("Profile") {
    var state = OnboardingFeature.State()
    state.step = .profile

    return OnboardingView(
        store: Store(initialState: state) {
            OnboardingFeature()
        }
    )
}
