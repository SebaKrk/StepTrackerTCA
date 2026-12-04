//
//  CodeEntryFeature.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import SharedModels

/// Collects the class code shown on the coach's screen and hands it over once complete.
@Reducer
struct CodeEntryFeature {

    // MARK: - Dependencies

    /// Clock for the short pause before a complete code is handed over.
    @Dependency(\.continuousClock) var clock

    // MARK: - Reducer

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {

            // MARK: - View Actions

            case let .view(.digitTapped(digit)):
                guard !state.isComplete else { return .none }
                state.digits.append(String(digit))
                guard state.isComplete else { return .none }
                let code = state.digits
                // A short beat so the last digit is seen before the screen moves on.
                return .run { [clock] send in
                    try await clock.sleep(for: Self.completionDelay)
                    await send(.delegate(.codeEntered(code)))
                }

            case .view(.deleteTapped):
                guard !state.isComplete, !state.digits.isEmpty else { return .none }
                state.digits.removeLast()
                return .none

            case .view(.cancelTapped):
                // A complete code is already on its way; backing out now would answer twice.
                guard !state.isComplete else { return .none }
                return .send(.delegate(.cancelled))

            // MARK: - Delegate

            case .delegate:
                return .none
            }
        }
    }
}

extension CodeEntryFeature {

    /// How long the complete code stays on screen before it is handed over.
    nonisolated static let completionDelay: Duration = .milliseconds(250)
}
