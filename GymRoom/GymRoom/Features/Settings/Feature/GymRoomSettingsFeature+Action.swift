//
//  GymRoomSettingsFeature+Action.swift
//  GymRoom
//
//  Created by Sebastian Ściuba
//

import ComposableArchitecture
import Foundation

extension GymRoomSettingsFeature {

    @CasePathable
    enum Action: ViewAction {

        /// Actions sent by the view.
        case view(View)

        enum View {

            /// The trainer flipped the "Collect logs" switch.
            case logRecordingToggled(Bool)
        }
    }
}
