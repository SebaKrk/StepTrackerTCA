//
//  ConfigurationFeature+Action.swift
//  MyFitnessJournal
//
//  Created by Sebastian Sciuba on 12/09/2025.
//

import ComposableArchitecture
import SwiftUI
import SharedModels
import HealthHub

/// Implementation of `ConfigurationFeature` action
extension ConfigurationFeature {
    
    @CasePathable
    enum Action: ViewAction {
        
        // MARK: - Core Actions
        
        case core(Internal)
        
        enum Internal {
            /// Aktualizacja statusu Bluetooth w ConfigurationFeature
            case bluetoothStatusChanged(BluetoothStatus)
            
            /// The paired Apple Watch's status was read.
            case watchConnectivityStatusChange(WatchConnectivityStatus)
            
            /// Pushes the Bluetooth devices screen inside the setup sheet.
            case openBluetoothFeature(BluetoothStatus)
            
            /// Subscribes to the live Bluetooth status stream.
            case startBluetoothStatusMonitoring

            /// Subscribes to the live HR-sensor presence stream so the picker's
            /// "connected" status updates without leaving and re-entering the screen.
            case startHRConnectionMonitoring

            /// A heart-rate sensor connected or disconnected.
            case heartRateConnectionChanged(Bool)
             
        }
        
        // MARK: - View Actions
        
        case view(View)
        
        @CasePathable
        enum View {
            /// Widok się pojawił - sprawdź status Bluetooth
            case viewDidAppear
            
            /// User nacisnął przycisk zamknięcia
            case closeButtonTapped
            
            /// User nacisnął przycisk START
            case startButtonTapped
            
            /// Opens the Bluetooth screen, whatever the radio's state is.
            case scanningBluetoothButtonTapped

            /// An activity reached the centre of the wheel; `nil` when the wheel reports none.
            case workoutSelected(WorkoutType?)

            /// A heart-rate source tile was tapped; another sensor is picked only after its reminder is confirmed.
            case deviceSelected(DeviceOption)

            /// The sheet was dragged to another height.
            case sheetDetentChanged(PresentationDetent)

            /// The height the whole setup needs was measured.
            case setupHeightChanged(CGFloat)

        }
        
        // MARK: - Delegate Actions
        
        case delegate(DelegateAction)
        
        enum DelegateAction: Equatable {
            /// Rozpocznij trening z wybranym typem ćwiczenia i urządzeniem.
            /// `device` niesie jawny wybór usera: `.iphone` = dosłownie iPhone
            /// (nigdy Watch-primary), `.watch` = Watch-primary; `nil` (defensywa) →
            /// auto-detekcja w Session (podłączony pasek BLE > zegarek).
            case start(WorkoutType, DeviceOption?)
        }
        
        // MARK: - Destination
        
        /// Navigation destination actions
        case destination(PresentationAction<Destination.Action>)
    }
}
