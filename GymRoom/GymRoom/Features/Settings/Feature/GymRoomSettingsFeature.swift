//
//  GymRoomSettingsFeature.swift
//  GymRoom
//
//  Created by Sebastian Ściuba
//

import ComposableArchitecture
import Foundation

/// The Settings section of the sidebar: choices the box makes once for this iPad.
@Reducer
struct GymRoomSettingsFeature {

    /// Searches addresses for the default location field.
    @Dependency(\.addressSearchClient) var addressSearchClient

    /// Delays the address search until the trainer stops typing.
    @Dependency(\.continuousClock) var clock

    /// Identifies the running address search so a new keystroke can replace it.
    nonisolated enum CancelID: Hashable, Sendable {

        /// The stream of address suggestions.
        case addressSuggestions

        /// The lookup of a tapped suggestion's coordinates.
        case addressResolve
    }

    var body: some Reducer<State, Action> {
        Reduce<State, Action> { state, action in
            switch action {

            case let .view(.logRecordingToggled(isOn)):
                state.$isLogRecordingEnabled.withLock { $0 = isOn }
                return .none

            case .view(.viewDidDisappear):
                state.locationSuggestions = []
                return .cancel(id: CancelID.addressSuggestions)

            case let .view(.defaultLocationChanged(text)):
                // The field can report the same text again; that must not drop the coordinates.
                guard text != state.defaultLocation else { return .none }
                state.$defaultLocation.withLock { $0 = text }
                // A hand-typed address has no coordinates.
                state.$defaultLatitude.withLock { $0 = nil }
                state.$defaultLongitude.withLock { $0 = nil }
                guard !text.trimmingCharacters(in: .whitespaces).isEmpty else {
                    state.locationSuggestions = []
                    return .merge(
                        .cancel(id: CancelID.addressSuggestions),
                        .cancel(id: CancelID.addressResolve)
                    )
                }
                return .merge(
                    // Coordinates of an earlier tap must not land on the newly typed text.
                    .cancel(id: CancelID.addressResolve),
                    .run { [addressSearchClient, clock] send in
                        try? await clock.sleep(for: .milliseconds(250))
                        for await suggestions in addressSearchClient.suggestions(text) {
                            await send(.addressSuggestionsUpdated(suggestions))
                        }
                    }
                    .cancellable(id: CancelID.addressSuggestions, cancelInFlight: true)
                )

            case let .view(.addressSuggestionTapped(suggestion)):
                state.$defaultLocation.withLock { $0 = suggestion.displayAddress }
                state.locationSuggestions = []
                return .merge(
                    .cancel(id: CancelID.addressSuggestions),
                    .run { [addressSearchClient] send in
                        guard let resolved = try? await addressSearchClient.resolve(suggestion) else { return }
                        await send(.addressResolved(resolved))
                    }
                    .cancellable(id: CancelID.addressResolve, cancelInFlight: true)
                )

            case let .addressSuggestionsUpdated(suggestions):
                state.locationSuggestions = suggestions
                return .none

            case let .addressResolved(resolved):
                state.$defaultLatitude.withLock { $0 = resolved.latitude }
                state.$defaultLongitude.withLock { $0 = resolved.longitude }
                return .none
            }
        }
    }
}
