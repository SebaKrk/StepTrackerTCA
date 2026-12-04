//
//  ExerciseEditorFeature+Action.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 21/02/2026.
//

import ComposableArchitecture
import SharedModels
import Foundation

extension ExerciseEditorFeature {

    @CasePathable
    enum Action: ViewAction, BindableAction {

        // MARK: - Binding

        case binding(BindingAction<State>)

        // MARK: - View

        case view(View)

        @CasePathable
        enum View {
            /// User tapped Save.
            case saveTapped
            /// User tapped Delete (edit mode only).
            case deleteTapped
            /// User tapped the exercise type row to open the picker.
            case pickExerciseTapped
            /// User switched "Bar complex": the exercise becomes a unit of several movements, or an ordinary one.
            case complexToggled(Bool)
            /// User tapped "Add movement" in a bar complex to open the picker.
            case addComplexPartTapped
            /// User removed one movement of the bar complex.
            case removeComplexPart(index: Int)
            /// User selected how the exercise's equipment should be resolved.
            case equipmentSelectionChanged(ExerciseEquipmentSelection)
            /// User toggled the whole Target section — clears the single target,
            /// the per-set scheme and any max effort when disabled.
            case targetToggled(Bool)
            /// User changed the target type (reps → meters → sets, etc.) preserving the current value.
            case targetTypeChanged(ExerciseTargetType)
            /// User changed the target value via stepper.
            case targetValueChanged(Int)
            /// User switched "Max effort": the exercise keeps a unit and loses its value.
            case maxEffortToggled(Bool)
            /// User changed the number of sets via stepper (target type = sets).
            case setsCountChanged(Int)
            /// User changed the reps of a single set (target type = sets).
            case setRepsChanged(index: Int, reps: Int)
        }

        // MARK: - Alert

        case alert(PresentationAction<Alert>)

        enum Alert {
            case deleteConfirmed
        }

        // MARK: - Destination

        case destination(PresentationAction<Destination.Action>)

        // MARK: - Delegate

        case delegate(Delegate)

        enum Delegate {
            /// Editor saved an exercise — parent should upsert it.
            case saved(ExerciseSession)
            /// Editor deleted an exercise — parent should remove it.
            case deleted(UUID)
        }
    }
}
