//
//  PersonProfileEditFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 21/03/2026.
//

import ComposableArchitecture
import Foundation
import IssueReporting
import SharedModels

@Reducer
struct PersonProfileEditFeature {

    // MARK: - Dependency

    @Dependency(\.userProfileClient) var userProfileClient
    @Dependency(\.dismiss) var dismiss

    // MARK: - Reducer

    var body: some Reducer<State, Action> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .binding:
                return .none

            case .view(.saveButtonTapped):
                let edited = UserProfile(
                    id: state.id,
                    email: state.email,
                    name: state.name,
                    surname: state.surname,
                    nickname: state.nickname
                )
                return .run { send in
                    // Saving replaces the whole row, so the fields this form does not show
                    // (onboarding date, account) come from the stored profile.
                    var profile = try await userProfileClient.fetch() ?? edited
                    profile.email = edited.email
                    profile.name = edited.name
                    profile.surname = edited.surname
                    profile.nickname = edited.nickname
                    try await userProfileClient.save(profile)
                    await send(.delegate(.profileSaved))
                } catch: { error, _ in
                    reportIssue(error)
                }

            case .view(.cancelButtonTapped):
                return .run { _ in await dismiss() }

            case .delegate:
                return .none
            }
        }
    }

}
