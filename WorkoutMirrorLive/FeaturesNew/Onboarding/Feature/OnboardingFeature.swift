//
//  OnboardingFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 14/11/2026.
//

import ComposableArchitecture
import Foundation
import HealthHub
import IssueReporting
import SharedModels

@Reducer
struct OnboardingFeature {

    // MARK: - Dependency

    @Dependency(\.authorizationManager) var authorizationManager
    @Dependency(\.userProfileClient) var userProfileClient
    @Dependency(\.teamClient) var teamClient
    @Dependency(\.dismiss) var dismiss
    @Dependency(\.uuid) var uuid
    @Dependency(\.date.now) var now

    // MARK: - Reducer

    var body: some Reducer<State, Action> {
        BindingReducer()
        Reduce { state, action in
            switch action {

                // MARK: - Binding
            case .binding(\.nickname):
                state.hasEditedNickname = true
                return .none

            case .binding(\.name), .binding(\.surname):
                guard !state.hasEditedNickname else { return .none }
                state.nickname = NicknameSuggestion.make(
                    name: state.name,
                    surname: state.surname
                )
                return .none

            case .binding:
                return .none

                // MARK: - Action
            case let .healthStepResolved(isDue):
                guard state.step == .records else { return .none }
                state.step = isDue ? .health : .profile
                return .none

            case .healthAnswered:
                guard state.step == .health else { return .none }
                state.isRequestingHealth = false
                state.step = .profile
                return .none

            case let .saveFinished(didSucceed):
                state.isSaving = false

                guard didSucceed else { return .none }

                // The screen closes itself rather than handing the parent a
                // delegate to nil the state on. The parent's write landed
                // before `ifLet` ran, so the child was already gone when its
                // own action arrived.
                return .run { _ in await dismiss() }

                // MARK: - View Action
            case .view(.nextTapped):
                switch state.step {
                case .welcome:
                    state.step = .readiness
                    return .none

                case .readiness:
                    state.step = .scan
                    return .none

                case .scan:
                    state.step = .records
                    return .none

                case .records:
                    // A failed or unavailable check reads as "not due", so the flow never hangs on it.
                    return .run { [authorizationManager] send in
                        await send(.healthStepResolved(await authorizationManager.needsAuthorizationRequest()))
                    }

                case .health, .profile:
                    return .none
                }

            case .view(.backTapped):
                switch state.step {
                case .readiness:
                    state.step = .welcome

                case .scan:
                    state.step = .readiness

                case .records:
                    state.step = .scan

                case .welcome, .health, .profile:
                    break
                }
                return .none

            case .view(.healthContinueTapped):
                guard state.step == .health, !state.isRequestingHealth else { return .none }
                state.isRequestingHealth = true

                // Success only means the request was delivered, not that access was granted.
                return .run { [authorizationManager] send in
                    _ = await authorizationManager.requestAuthorization()
                    await send(.healthAnswered)
                }

            case .view(.continueTapped):
                guard state.canContinue else { return .none }
                return save(&state)

            case .view(.skipTapped):
                guard state.step == .profile, !state.isSaving else { return .none }

                // Skipping adds no names but keeps ones stored by an earlier build; the nickname is asked for where it is first shown.
                state.name = state.existing?.name ?? ""
                state.surname = state.existing?.surname ?? ""
                state.nickname = state.existing?.nickname ?? ""
                state.focus = nil
                return save(&state)
            }
        }
    }

    // MARK: - Save

    /// Writes the form as the profile, with the onboarding date set, and reports back with `saveFinished`.
    private func save(_ state: inout State) -> Effect<Action> {
        state.isSaving = true

        let profile = UserProfile(
            id: state.existing?.id ?? uuid(),
            email: state.existing?.email ?? "",
            name: state.name.trimmingCharacters(in: .whitespacesAndNewlines),
            surname: state.surname.trimmingCharacters(in: .whitespacesAndNewlines),
            nickname: state.nickname.trimmingCharacters(in: .whitespacesAndNewlines),
            onboardedAt: state.existing?.onboardedAt ?? now
        )

        return .run { [userProfileClient, teamClient] send in
            // Offline must not hold anyone at the door. The account is
            // created on the next launch instead; nothing stored here
            // depends on it yet.
            var completed = profile
            completed.accountUid = (try? await teamClient.ensureSignedIn()) ?? ""

            try await userProfileClient.save(completed)
            await send(.saveFinished(true))
        } catch: { error, send in
            reportIssue(error)
            await send(.saveFinished(false))
        }
    }
}
