//
//  NightVitalsCardFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import ComposableArchitecture
import Foundation
import HealthHub
import OSLog
import SharedModels
import SwiftUI

@Reducer
struct NightVitalsCardFeature {

    // MARK: - Dependency

    /// Reads last night's vitals and asks Health for access to them.
    @Dependency(\.nightVitalsClient) var nightVitalsClient

    /// The current time, which decides whether the readings on the card are still fresh.
    @Dependency(\.date.now) var now

    /// Resolves whether two times fall on the same day.
    @Dependency(\.calendar) var calendar

    /// Times the shortest shimmer.
    @Dependency(\.continuousClock) var clock

    // MARK: - Properties

    /// How long readings read from Health stay fresh, so a stream of health updates does not reread 50 days.
    private static let freshnessInterval: TimeInterval = 30 * 60

    /// Shortest time the shimmer stays on screen, so a quick read does not make it flash.
    private static let minimumShimmerDuration: Duration = .milliseconds(500)

    // MARK: - Cancel ID

    /// Identifies the read in flight, so a newer one replaces it.
    nonisolated enum CancelID: Hashable, Sendable {

        /// The read of last night's vitals.
        case load
    }

    // MARK: - Reducer

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {

                // MARK: - Action
            case .refreshIfStale:
                if let loadedAt = state.loadedAt,
                   now.timeIntervalSince(loadedAt) < Self.freshnessInterval,
                   calendar.isDate(loadedAt, inSameDayAs: now) {
                    return .none
                }

                return .send(.internal(.load))

                // MARK: - Internal Action
            case let .internal(.contentLoaded(content)):
                state.isRefreshing = false

                // An open detail screen lives on the card, so an empty answer waits until it is closed.
                if state.destination != nil, !content.hasReadings {
                    state.loadedAt = nil
                    return .none
                }

                state.content = content
                state.loadedAt = content.hasReadings ? now : nil
                return .none

            case .internal(.load):
                return .run { send in
                    // Runs alongside the read, so a longer read is not made any longer.
                    async let minimumShimmer: Void = clock.sleep(for: Self.minimumShimmerDuration)

                    do {
                        guard try await !nightVitalsClient.needsAccessRequest() else {
                            try await minimumShimmer
                            await send(.internal(.contentLoaded(.needsAccess)), animation: .default)
                            return
                        }

                        let content: Content

                        switch try await nightVitalsClient.fetch() {
                        case .awaitingSleepData:
                            content = .awaitingSleepData
                        case .noData:
                            content = .noData
                        case let .ready(snapshot):
                            content = .ready(snapshot)
                        }

                        try await minimumShimmer
                        await send(.internal(.contentLoaded(content)), animation: .default)
                    } catch {
                        // A newer read replaced this one; nothing failed.
                        guard !Task.isCancelled else { return }

                        Logger.stats.error("Night vitals failed: \(error.localizedDescription, privacy: .public)")
                        try? await minimumShimmer
                        await send(.internal(.loadFailed), animation: .default)
                    }
                }
                .cancellable(id: CancelID.load, cancelInFlight: true)

            case .internal(.loadFailed):
                // A failed read keeps what is already shown; only a card with nothing yet falls back.
                state.isRefreshing = false
                guard state.isAwaitingFirstAnswer else { return .none }
                state.content = .noData
                return .none

                // MARK: - View Action
            case .view(.refresh):
                state.isRefreshing = state.content.hasReadings
                return .send(.internal(.load))

            case .view(.showDetailsButtonTapped):
                guard case let .ready(snapshot) = state.content else { return .none }
                state.destination = .details(NightVitalsDetailFeature.State(snapshot: snapshot))
                return .none

            case .view(.grantAccessButtonTapped):
                return .run { send in
                    await nightVitalsClient.requestAccess()
                    await send(.internal(.load))
                }

            case .view(.unlockButtonTapped):
                return .send(.delegate(.unlockRequested))

                // MARK: - Destination
            case .destination(.dismiss):
                // Catches up with an answer that was held back while the details were open.
                return .send(.refreshIfStale)

            case .destination(_):
                return .none

                // MARK: - Delegate
            case .delegate(_):
                return .none
            }
        }
        .ifLet(\.$destination, action: \.destination)
    }

}
