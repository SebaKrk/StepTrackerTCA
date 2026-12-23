//
//  StatsFeature.swift
//  MyFitnessJournal
//
//  Created by Sebastian Sciuba on 20/08/2025.
//

import ComposableArchitecture
import Foundation
import HealthHub
import OSLog
import SharedModels
import SwiftUI

@Reducer
struct StatsFeature {
    
    // MARK: - Dependency
    
    @Dependency(\.authorizationManager) var authorizationManager
    @Dependency(\.dataAnalyzerClient) var dataAnalyzerClient 
    @Dependency(\.subscriptionClient) var subscriptionClient
    @Dependency(\.trainingReadinessBackgroundManager) var trainingReadinessBackgroundManager
    @Dependency(\.trainingReadinessClient) var trainingReadinessClient
    
    // MARK: - Reducer
    
    var body: some Reducer<State, Action> {
        Reduce<State, Action> { state, action in
            switch action {
                
                // MARK: - Action
            case let .changeViewState(viewState):
                state.viewState = viewState
                return .none
                
            case let .selectedPickerChange(value):
                state.context = value
                if value == .analytics, state.analytics == nil {
                    return .send(.initializeAnalytics)
                }
                if value == .exercises, state.exerciseAnalytics == nil {
                    return .send(.initializeExerciseAnalytics)
                }
                return .none

            case .resetToRoot:
                // One tap does the first of these that applies: close what is
                // open, then scroll back, then return to the first segment.
                // See `ActivitiesFeature.resetToRoot`.
                if state.destination != nil {
                    state.destination = nil
                    return .none
                }

                switch state.context {
                case .today where state.isTodayScrolled:
                    state.scrollToTopToken += 1
                    return .none
                case .analytics where state.analytics?.isScrolled == true:
                    return .send(.analytics(.scrollToTop))
                case .exercises where state.exerciseAnalytics?.isScrolled == true:
                    return .send(.exerciseAnalytics(.scrollToTop))
                default:
                    break
                }

                guard state.context != .today else { return .none }

                return .send(.selectedPickerChange(.today), animation: .default)

            case let .todayScrolledChanged(isScrolled):
                guard state.isTodayScrolled != isScrolled else { return .none }
                state.isTodayScrolled = isScrolled
                return .none

            case let .changeSubscriptionTier(value):
                return .run { _ in
                    await subscriptionClient.overrideTier(value)
                }
                
            case let .updateDataAnalyzer(isAvailable):
                state.isDataAnalyzerAvailable = isAvailable
                return .none
                
            case .initializeTrainingReadiness:
                state.trainingReadiness = .init()
                return .none
                
            case .initializeSummaryCard:
                state.summaryCard = .init()
                return .none
                
            case .initializeRingActivitiesSummary:
                state.ringActivitiesSummary = .init()
                return .none

            case .initializeNightVitals:
                state.nightVitals = .init()
                // The card hides itself when Health has nothing, so the parent starts its reads, not onAppear.
                return .send(.nightVitals(.view(.refresh)))

            case .initializeAnalytics:
                state.analytics = AnalyticsFeature.State()
                return .none

            case .initializeExerciseAnalytics:
                state.exerciseAnalytics = ExerciseAnalyticsFeature.State()
                return .none
                
            case .initializeChildren:
                return .merge(
                    .send(.initializeTrainingReadiness),
                    .send(.initializeSummaryCard),
                    .send(.initializeRingActivitiesSummary),
                    .send(.initializeNightVitals)
                )
                
            case .healthRequestAllowed:
                guard !state.isHealthRequestAllowed else { return .none }
                state.isHealthRequestAllowed = true
                return .send(.view(.viewDidAppear))

                // MARK: - View Action
            case .view(.viewDidAppear):
                // Gate still closed, or already initialized and observing - nothing to do
                guard state.isHealthRequestAllowed, state.trainingReadiness == nil else {
                    return .none
                }
                return .run { send in
                    let result = await self.authorizationManager.requestAuthorization()
                    
                    switch result {
                    case .success:
                        await send(.initializeChildren)
                        await send(.changeViewState(.success))
                        await send(.startObserving)
                        
                    case .failure(let error):
                        Logger.stats.error("Authorization failed: \(error.localizedDescription, privacy: .public)")
                        await send(.changeViewState(.failed))
                    }
                }

            case .view(.viewDidDisappear):
                // Observation intentionally kept alive — background updates need to flow
                // even when the Stats tab is not on screen.
                return .none

            case .startObserving:
                return .run { send in
                    for await update in await trainingReadinessBackgroundManager.healthDataUpdates() {
                        await send(.healthDataUpdated(update))
                    }
                }
                .cancellable(id: StatsFeatureCancelID.observation)
                
            case let .healthDataUpdated(update):
                // Trigger refresh for all sensitive components
                return refreshChildren(state: state, nightVitals: .refreshIfStale)
                
            case .view(.checkDataAnalyzerAvailability):
                return .run { send in
                    let isAvailable = try await dataAnalyzerClient.isAvailable()
                    await send((.updateDataAnalyzer(isAvailable)))
                }
                
            case .view(.dataAnalyzerButtonTapped):
                state.destination = .readinessAnalysis(ReadinessAnalysisFeature.State())
                return .none
                
            case .view(.pullToRefresh):
                Logger.stats.info("[PullToRefresh] handler — dispatching child refresh actions")
                return refreshChildren(state: state, nightVitals: .view(.refresh))
                
            case .view(.personButtonTapped):
                state.destination = .personSettings(PersonSettingsFeature.State())
                return .none

            case .view(.prBoardButtonTapped):
                state.destination = .prBoard(PRBoardFeature.State())
                return .none
                
            case let .view(.subscriptionTierButtonTapped(value)):
                return .send(.changeSubscriptionTier(value))

            case let .view(.trialEndedPreviewButtonTapped(strategy)):
                // Sample numbers until the offer reads the real counts.
                state.destination = .subscriptionOffer(
                    SubscriptionOfferFeature.State(
                        strategyOverride: strategy,
                        recordedWorkouts: 12,
                        savedPlans: 9,
                        personalRecords: 4
                    )
                )
                return .run { _ in
                    await subscriptionClient.overrideTier(.basic)
                }
                
                // MARK: - Destination
                
            case .destination(_):
                return .none
                
                // MARK: - Child
                
            case .trainingReadiness(.delegate(.unlockRequested)),
                 .summaryCard(.delegate(.unlockRequested)),
                 .nightVitals(.delegate(.unlockRequested)),
                 .analytics(.readinessTrend(.delegate(.unlockRequested))),
                 .analytics(.healthMetricsTrend(.delegate(.unlockRequested))):
                state.destination = .subscriptionOffer(SubscriptionOfferFeature.State())
                return .none

            case .trainingReadiness(.delegate(.refreshRequested)):
                return .send(.view(.pullToRefresh))

            case .trainingReadiness(.delegate(.healthAccessRequested)),
                 .summaryCard(.delegate(.healthAccessRequested)):
                return .run { send in
                    _ = await authorizationManager.requestAuthorization()
                    await send(.view(.pullToRefresh))
                }

            case .trainingReadiness(_):
                return .none

            case .summaryCard(_):
                return .none

            case .ringActivitiesSummary(_):
                return .none

            case .nightVitals(_):
                return .none

            case .analytics(_):
                return .none

            case .exerciseAnalytics(_):
                return .none
            }
        }
        .ifLet(\.$destination, action: \.destination)
        .ifLet(\.trainingReadiness, action: \.trainingReadiness) {
            TrainingReadinessFeature()
        }
        .ifLet(\.summaryCard, action: \.summaryCard) {
            HealthMetricSummaryCardFeature()
        }
        .ifLet(\.ringActivitiesSummary, action: \.ringActivitiesSummary) {
            RingActivitiesSummaryFeature()
        }
        .ifLet(\.nightVitals, action: \.nightVitals) {
            NightVitalsCardFeature()
        }
        .ifLet(\.analytics, action: \.analytics) {
            AnalyticsFeature()
        }
        .ifLet(\.exerciseAnalytics, action: \.exerciseAnalytics) {
            ExerciseAnalyticsFeature()
        }
    }

    // MARK: - Private Methods

    /// Refreshes every card; night vitals gets its own action, since its 50-day read must not follow every Health update.
    private func refreshChildren(
        state: State,
        nightVitals: NightVitalsCardFeature.Action
    ) -> Effect<Action> {
        var effects: [Effect<Action>] = [
            .send(.trainingReadiness(.view(.refresh))),
            .send(.summaryCard(.view(.refresh))),
            .send(.ringActivitiesSummary(.view(.refresh))),
            .send(.nightVitals(nightVitals)),
            .send(.changeViewState(.success))
        ]
        if state.analytics != nil {
            effects.append(.send(.analytics(.view(.refresh))))
        }
        // Hold the blocking effect for ~2s so `await store.send(...).finish()` in view
        // keeps the progress indicator on-screen while children do their refresh work.
        // Pragmatic compromise over delegate-counter coordination (which had re-entry
        // issues with HK observer cascades).
        effects.append(
            .run { _ in try? await Task.sleep(for: .seconds(2)) }
                .cancellable(id: StatsFeatureCancelID.refresh, cancelInFlight: true)
        )
        // Dropped before the children ask, not after: they share one
        // calculation, and the one from before the pull would answer both.
        return .concatenate(
            .run { _ in await trainingReadinessClient.invalidate() },
            .merge(effects)
        )
    }
      
}
