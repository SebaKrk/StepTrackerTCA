//
//  NicknamePromptFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 18/12/2026.
//

import ComposableArchitecture
import Foundation
import OSLog
import SharedModels

/// Asks for the nickname right before it is first shown to other people, and stores it in the profile.
@Reducer
struct NicknamePromptFeature {

    // MARK: - Dependency

    @Dependency(\.dismiss) var dismiss
    @Dependency(\.userProfileClient) var userProfileClient
    @Dependency(\.watchConnectivityClient) var watchConnectivityClient
    @Dependency(\.uuid) var uuid
    @Dependency(\.date.now) var now

    // MARK: - Reducer

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {

                // MARK: - View Action
            case let .view(.nicknameChanged(nickname)):
                state.nickname = nickname
                state.errorMessage = nil
                return .none

            case .view(.saveTapped):
                guard state.isSaveEnabled else { return .none }
                state.isSaving = true
                state.errorMessage = nil

                return .run { [nickname = state.trimmedNickname, userProfileClient, watchConnectivityClient, uuid, now] send in
                    // A skipped onboarding may have stored no profile at all; this one then counts as onboarded.
                    var profile = try await userProfileClient.fetch() ?? UserProfile(id: uuid(), onboardedAt: now)
                    profile.nickname = nickname
                    try await userProfileClient.save(profile)

                    // The Watch joins a class under this nickname too.
                    await watchConnectivityClient.publishAthlete()
                    await send(.saved(nickname))
                } catch: { error, send in
                    Logger.team.error("Nickname save failed: \(error.localizedDescription)")
                    await send(.failed(error.localizedDescription))
                }

            case .view(.cancelTapped):
                return .run { [dismiss] _ in await dismiss() }

                // MARK: - Action
            case let .saved(nickname):
                state.isSaving = false
                return .run { [dismiss] send in
                    await send(.delegate(.saved(nickname)))
                    await dismiss()
                }

            case let .failed(message):
                state.isSaving = false
                state.errorMessage = message
                return .none

            case .delegate:
                return .none
            }
        }
    }
}
