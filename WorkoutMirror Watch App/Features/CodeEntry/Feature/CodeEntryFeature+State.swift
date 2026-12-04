//
//  CodeEntryFeature+State.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import SharedModels

/// Implementation of `CodeEntryFeature` state.
extension CodeEntryFeature {

    @ObservableState
    struct State: Equatable {

        /// Digits typed so far, at most `JoinCode.length`.
        var digits: String = ""

        /// `true` once every digit is typed; the keypad stops taking input.
        var isComplete: Bool { digits.count >= JoinCode.length }
    }
}
