//
//  PercentLadderFeature+Action.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// Implementation of `PercentLadderFeature` actions.
extension PercentLadderFeature {

    @CasePathable
    enum Action: ViewAction {

        /// View-triggered actions.
        case view(View)

        /// Delegate actions sent to the parent feature.
        case delegate(Delegate)

        // MARK: - View Actions

        enum View {

            /// User tapped the button that closes the sheet.
            case closeTapped

            /// User tapped the button that puts the kilograms on the plan card.
            case applyTapped

            /// User tapped the button that takes the kilograms off the plan card.
            case revertTapped

            /// User moved the weight a movement's rows are counted from.
            case baseChanged(exerciseId: UUID, kilograms: Double)

            /// User tapped the button that counts a movement from its record again.
            case backToRecordTapped(exerciseId: UUID)

        }

        // MARK: - Delegate Actions

        @CasePathable
        enum Delegate {

            /// The athlete wants these ladders shown on the plan card.
            case applied([PercentLadder])

            /// The athlete wants the kilograms of these exercises removed from the plan card.
            case reverted([UUID])

        }
    }

}
