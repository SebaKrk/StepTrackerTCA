//
//  ActivityPlanScoreFeature+AlertState.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 23/12/2026.
//

import ComposableArchitecture
import Foundation

extension AlertState where Action == ActivityPlanScoreFeature.Action.Alert {

    /// Asks before the plan link is removed along with its results.
    static var confirmUnlink: Self {
        Self {
            TextState(String(localized: "Unlink plan?"))
        } actions: {
            ButtonState(role: .destructive, action: .confirmUnlink) {
                TextState(String(localized: "Unlink"))
            }
            ButtonState(role: .cancel) {
                TextState(String(localized: "Cancel"))
            }
        } message: {
            TextState(String(localized: "The results and exercise logs of this activity will be permanently deleted. The workout and the plan stay."))
        }
    }

    /// Tells the user the plan is still linked.
    static var unlinkFailed: Self {
        Self {
            TextState(String(localized: "Couldn't unlink the plan"))
        } actions: {
            ButtonState(role: .cancel) {
                TextState(String(localized: "OK"))
            }
        } message: {
            TextState(String(localized: "Nothing was deleted. Please try again."))
        }
    }
}
