//
//  OnboardingFeature+Action.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 14/11/2026.
//

import ComposableArchitecture

/// Implementation of `OnboardingFeature` action
extension OnboardingFeature {

    @CasePathable
    enum Action: ViewAction, BindableAction {

        // MARK: - Binding

        case binding(BindingAction<State>)

        // MARK: - Actions

        /// The profile write finished, successfully or not.
        case saveFinished(Bool)

        /// The check of whether the Health sheet is still due came back; `true` means it would still appear.
        case healthStepResolved(Bool)

        /// The Health permission request returned, whatever the person chose.
        case healthAnswered

        // MARK: - View Actions

        case view(View)

        enum View {

            /// Action triggered when the continue button on a Welcome, Readiness, Scan or Records screen is tapped.
            case nextTapped

            /// Action triggered when the back arrow on a Readiness, Scan or Records screen is tapped.
            case backTapped

            /// Action triggered when the continue button on the Health screen is tapped.
            case healthContinueTapped

            /// Action triggered when the continue button on the name form is tapped.
            case continueTapped

            /// Action triggered when the skip button on the name form is tapped.
            case skipTapped
        }

    }
}
