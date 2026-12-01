//
//  TrainingReadinessFeature+Action.swift
//  MyFitnessJournal
//
//  Created by Sebastian Sciuba on 27/09/2025.
//

import ComposableArchitecture
import Foundation
import SharedModels

/// Implementation of `TrainingReadinessFeature` action
extension TrainingReadinessFeature {
    
    @CasePathable
    enum Action: ViewAction {
        
        // MARK: - Internal actions
        
        case `internal`(Internal)
        
        enum Internal {
            
            /// Moves the card to a new content state
            case changeContentState(ContentState)

            /// Action triggered after readiness calculation completes
            case readinessCalculated(TrainingReadinessResult)

            /// Action triggered when the night has not ended yet
            case awaitingSleepData(expectedBy: Date?)

            /// Clears any previous score and reports why there is none.
            ///
            /// One action for every "no score" branch, so the state fields cannot
            /// end up contradicting each other.
            case noScore(ContentState)

            /// Action triggered when the night should have closed by now
            case awaitingDeadlineReached

            /// Action triggered when calculation fails
            case calculationFailed(String)
            
            /// Initiates the training readiness data loading process
            case loadReadinessData

            /// Updates the color state based on the current readiness level
            case changeColor
        }
        
        // MARK: - View actions
        
        case view(View)
        
        enum View {
            
            /// The action responsible for completing tasks as soon as the view is displayed.
            case viewDidAppear
            
            /// Action triggered when user pulls to refresh
            case refresh
            
            /// Action triggered when retry button is tapped
            case retryButtonTapped

            /// Action triggered when the explanation button is tapped
            case infoButtonTapped

            /// Action triggered when the unlock button on the locked card is tapped
            case unlockButtonTapped

            /// Action triggered when the grant access button on the overlay is tapped
            case grantAccessButtonTapped
        }
        
        // MARK: - Destination Action

        case destination(PresentationAction<Destination.Action>)

        // MARK: - Delegate Action
        
        case delegate(Delegate)
        
        enum Delegate {

            ///
            case refreshRequested

            /// Asks the parent to present the offer of Pro.
            case unlockRequested

            /// Asks the parent to request Health access.
            case healthAccessRequested

            /// Signals to parent that this feature has finished its refresh cycle
            /// (entered a terminal state — `.ready`, `.noData`, or `.unauthorized`).
            case refreshDidComplete
        }
    }
    
}
