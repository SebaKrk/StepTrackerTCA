//
//  ActivitiesFeature+Action.swift
//  MyFitnessJournal
//
//  Created by Sebastian Sciuba on 15/12/2025.
//

import ComposableArchitecture

/// Implementation of `ActivitiesFeature` actions.
extension ActivitiesFeature {
    
    @CasePathable
    enum Action: ViewAction {
        
        // MARK: - Actions
        
        /// Actions sent by the view.
        case view(View)

        /// Updates the selected tab context (activity/plans/team).
        case selectedPickerChange(TrainingTabContext)

        /// Returns the tab to the state it opens in — sent when its tab bar item
        /// is tapped while it is already the selected tab.
        case resetToRoot

        // MARK: - Child Features
        
        /// Forwards actions to the Personal Activity feature.
        case personalActivity(PersonalActivityFeature.Action)
        
        /// Forwards actions to the Plans feature.
        case plans(PlansFeature.Action)

        /// Forwards actions to the Team feature.
        case team(TeamFeature.Action)

        @CasePathable
        enum View {

            /// Called when the tab appears.
            case viewDidAppear
        }
    }
    
}
