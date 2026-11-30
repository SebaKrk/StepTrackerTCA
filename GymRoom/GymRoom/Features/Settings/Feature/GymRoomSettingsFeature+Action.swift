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

        /// The address search returned new suggestions for the typed text.
        case addressSuggestionsUpdated([AddressSuggestion])

        /// The tapped suggestion was resolved to coordinates.
        case addressResolved(ResolvedAddress)

        enum View {

            /// The trainer left Settings; a running address search stops.
            case viewDidDisappear

            /// The trainer flipped the "Collect logs" switch.
            case logRecordingToggled(Bool)

            /// The trainer edited the default location text.
            case defaultLocationChanged(String)

            /// The trainer tapped an address suggestion.
            case addressSuggestionTapped(AddressSuggestion)
        }
    }
}
