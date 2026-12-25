//
//  ConfigurationFeature+State.swift
//  MyFitnessJournal
//
//  Created by Sebastian Sciuba on 12/09/2025.
//

import ComposableArchitecture
import SwiftUI
import SharedModels
import HealthHub

/// Implementation of `ConfigurationFeature` state
extension ConfigurationFeature {
    
    @ObservableState
    struct State {
        
        // MARK: - Properties
        
        /// Activity of the last regular start, as a `WorkoutType.storageKey` value.
        @Shared(.appStorage(.lastWorkoutType))
        var lastWorkoutKey: String?

        /// Heart-rate source of the last start, as a `DeviceOption.storageKey` value.
        @Shared(.appStorage(.lastHeartRateDevice))
        var lastDeviceKey: String?

        /// Activity set by a plan; the user cannot change it.
        let lockedWorkout: WorkoutType?

        /// Activity picked for this workout.
        var selectedWorkout: WorkoutType? = nil

        /// Heart-rate source picked for this workout.
        var selectedDevice: DeviceOption? = nil

        /// Whether Start was already tapped, so a second tap cannot start another workout.
        var isStarting = false

        /// Aktualny status Bluetooth (ready/disabled/unknown etc.)
        var bluetoothStatus: BluetoothStatus = .unknown

        /// Whether an Apple Watch is paired; `.unknown` until it is checked.
        var watchConnectivityStatus: WatchConnectivityStatus = .unknown

        /// Whether a heart-rate sensor is connected to this iPhone.
        var isHeartRateConnected: Bool = false

        /// Whether this presentation already started Bluetooth monitoring; returning from a pushed screen re-fires `onAppear`.
        var hasStartedMonitoring = false

        /// Whether the sheet is pulled up to its full height.
        var isSheetExpanded = false

        /// Measured height that shows the whole setup without scrolling; `nil` until the first layout.
        var compactHeight: CGFloat? = nil

        // MARK: - Computed Properties

        /// Current height of the setup sheet.
        var sheetDetent: PresentationDetent {
            isSheetExpanded ? .large : compactDetent
        }

        /// Height the sheet opens at: as tall as its content, or an estimate until that is measured.
        var compactDetent: PresentationDetent {
            compactHeight.map { .height($0) } ?? .fraction(0.53)
        }

        /// Whether both choices are made and the start is not under way yet.
        var canStart: Bool {
            selectedWorkout != nil && selectedDevice != nil && !isStarting
        }

        /// Activities on the wheel; a plan leaves only its own.
        var workoutOptions: [WorkoutType] {
            lockedWorkout.map { [$0] } ?? WorkoutType.allCases
        }

        /// Sources in display order; joining a running Watch session is not implemented, so `.mirror` stays hidden.
        var deviceOptions: [DeviceOption] {
            [.watch, .hrBelt, .airPods, .iphone]
        }

        /// Whether the picked source is a sensor this app can look for over Bluetooth.
        var canFindSensor: Bool {
            selectedDevice == .hrBelt || selectedDevice == .iphone
        }

        /// State of the picked source; `nil` when this screen cannot tell.
        var selectedDeviceStatus: HeartRateSourceStatus? {
            switch selectedDevice {
            case .hrBelt:
                guard bluetoothStatus != .unknown, bluetoothStatus != .unauthorized else { return nil }
                return bluetoothStatus == .ready && isHeartRateConnected ? .connected : .disconnected
            case .watch:
                switch watchConnectivityStatus {
                case .ready:
                    return .paired
                case .notPaired, .notSupported, .appNotInstalled:
                    return .notPaired
                case .unknown, .unreachable:
                    return nil
                }
            case .airPods, .iphone, .mirror, nil:
                return nil
            }
        }

        // MARK: - Destination

        /// Navigation destination state
        @Presents var destination: Destination.State?

        // MARK: - Init

        /// `lockedWorkout` set means the caller already knows the activity (a plan start).
        init(lockedWorkout: WorkoutType? = nil) {
            self.lockedWorkout = lockedWorkout
            self.selectedWorkout = lockedWorkout ?? lastWorkoutKey.flatMap(WorkoutType.init(storageKey:)) ?? .cross
            self.selectedDevice = lastDeviceKey.flatMap(DeviceOption.init(storageKey:))
        }
    }
}
