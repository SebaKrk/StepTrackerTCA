//
//  ConfigurationFeature.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 23/08/2025.
//

import ComposableArchitecture
import SwiftUI
import SharedModels
import HealthHub

@Reducer
struct ConfigurationFeature {
    
    // MARK: - Dependency
    
    @Dependency(\.dismiss) var dismiss
    @Dependency(\.bluetoothClient) var bluetoothClient
    @Dependency(\.watchConnectivityClient) var watchConnectivityClient
    
    // MARK: - Reducer
    
    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
                
                // MARK: - Core Action
            case let .core(.bluetoothStatusChanged(status)):
                state.bluetoothStatus = status
                
                /// Jeśli BluetoothFeature jest otwarty, przekaż mu status
                if case .bluetoothFeature = state.destination {
                    return .send(.destination(.presented(.bluetoothFeature(.bluetoothStatusChanged(status)))))
                }
                return .none
                
            case let .core(.heartRateConnectionChanged(isConnected)):
                state.isHeartRateConnected = isConnected
                return .none
                
            case .core(.startBluetoothStatusMonitoring):
                return .run { send in
                    let statusStream = await bluetoothClient.statusUpdates()
                    
                    for await status in statusStream {
                        // Presence read before power-on is always empty, so it is read again ahead of `.ready`.
                        if status == .ready {
                            let devices = await bluetoothClient.checkConnectedDevicesFirst()
                            await send(.core(.heartRateConnectionChanged(!devices.isEmpty)))
                        }
                        await send(.core(.bluetoothStatusChanged(status)))
                    }
                }
                .cancellable(id: "bluetoothStatusMonitoring")

            case .core(.startHRConnectionMonitoring):
                return .run { send in
                    let presenceStream = await bluetoothClient.connectedHRSensorPresence()
                    for await isConnected in presenceStream {
                        await send(.core(.heartRateConnectionChanged(isConnected)))
                    }
                }
                .cancellable(id: "hrConnectionMonitoring")
                
            case let .core(.watchConnectivityStatusChange(status)):
                state.watchConnectivityStatus = status
                return .none
                
                // MARK: - View Action
            case .view(.viewDidAppear):
                guard !state.hasStartedMonitoring else { return .none }
                state.hasStartedMonitoring = true
                return .concatenate(
                    .run { _ in
                        await bluetoothClient.initializeBluetooth()
                        await watchConnectivityClient.initializeWatchConnectivity()
                    },
                    checkBelt(),
                    .send(.core(.startBluetoothStatusMonitoring)),
                    // Live HR-connection updates — the one-shot check above only sets
                    // the initial value; this keeps the picker's "connected" status
                    // fresh when a sensor links while the screen is open.
                    .send(.core(.startHRConnectionMonitoring)),
                    checkWatch()
                )
                
            case .view(.closeButtonTapped):
                return .run { send in
                    await self.dismiss()
                }
                
            case let .view(.workoutSelected(workout)):
                guard let workout else { return .none }
                state.selectedWorkout = workout
                return .none

            case .view(.deviceSelected(.iphone)):
                state.destination = .broadcastAlert(.broadcastReminder)
                return .none

            case let .view(.deviceSelected(device)):
                state.selectedDevice = device
                return checkSource(device, isWatchKnown: state.watchConnectivityStatus != .unknown)

            case let .view(.sheetDetentChanged(detent)):
                state.isSheetExpanded = detent == .large
                return .none

            case let .view(.setupHeightChanged(height)):
                // The full-height sheet stretches its content, so only the compact one is measured.
                guard !state.isSheetExpanded, state.compactHeight != height else { return .none }
                state.compactHeight = height
                return .none

            case .view(.startButtonTapped):
                guard state.canStart, let workout = state.selectedWorkout, let device = state.selectedDevice
                else { return .none }
                state.isStarting = true
                state.$lastDeviceKey.withLock { $0 = device.storageKey }
                // A plan start must not replace the activity picked day to day.
                if state.lockedWorkout == nil {
                    state.$lastWorkoutKey.withLock { $0 = workout.storageKey }
                }
                return .run { send in
                    await send(.delegate(.start(workout, device)))
                    await self.dismiss()
                }

            case .view(.scanningBluetoothButtonTapped):
                return .send(.core(.openBluetoothFeature(state.bluetoothStatus)))

            case let .core(.openBluetoothFeature(bluetoothStatus)):
                state.destination = .bluetoothFeature(BluetoothFeature.State(bluetoothStatus: bluetoothStatus))
                return .none
                
                // MARK: - Delegate Action
            case .delegate(_):
                return .none
                
                // MARK: - Destination Action
            case .destination(.presented(.broadcastAlert(.confirmTapped))):
                state.selectedDevice = .iphone
                return .none

            case .destination(_):
                return .none
            }
        }
        .ifLet(\.$destination, action: \.destination)
    }

    // MARK: - Source Checks

    /// Reads the state of the source that was just picked; the other sources cannot be checked before the start.
    private func checkSource(_ device: DeviceOption, isWatchKnown: Bool) -> Effect<Action> {
        switch device {
        case .watch:
            // Pairing reads as missing until the check made on opening is done, and that one reports by itself.
            isWatchKnown ? checkWatch() : .none
        case .hrBelt:
            checkBelt()
        case .airPods, .iphone, .mirror:
            .none
        }
    }

    /// Reads whether an Apple Watch is paired.
    private func checkWatch() -> Effect<Action> {
        .run { send in
            let status = await watchConnectivityClient.checkWatchStatus()
            await send(.core(.watchConnectivityStatusChange(status)))
        }
    }

    /// Reads Bluetooth and the belt; status is read first and sent last, so `.ready` always follows a presence read taken after power-on.
    private func checkBelt() -> Effect<Action> {
        .run { send in
            let status = await bluetoothClient.getCurrentStatus()
            let devices = await bluetoothClient.checkConnectedDevicesFirst()
            await send(.core(.heartRateConnectionChanged(!devices.isEmpty)))
            await send(.core(.bluetoothStatusChanged(status)))
        }
    }
}
