//
//  ConfigurationView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Sciuba on 23/08/2025.
//

import ComposableArchitecture
import SwiftUI
import SharedModels

@ViewAction(for: ConfigurationFeature.self)
struct ConfigurationView: View {

    // MARK: - Properties

    /// Store of the workout setup screen.
    @Bindable var store: StoreOf<ConfigurationFeature>

    // MARK: - Body

    var body: some View {
        NavigationStack {
            setupContent
                .navigationTitle(navigationTitle)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        closeButton
                    }
                    if store.canFindSensor {
                        ToolbarItem(placement: .topBarTrailing) {
                            findSensorButton
                        }
                    }
                }
                .animation(.snappy, value: store.canFindSensor)
                .onAppear {
                    send(.viewDidAppear)
                }
                .navigationDestination(
                    item: $store.scope(
                        state: \.destination?.bluetoothFeature,
                        action: \.destination.bluetoothFeature)
                ) { bluetoothStore in
                    BluetoothView(store: bluetoothStore)
                }
                .alert(
                    $store.scope(
                        state: \.destination?.broadcastAlert,
                        action: \.destination.broadcastAlert)
                )
        }
        .presentationDetents(
            [store.compactDetent, .large],
            selection: $store.sheetDetent.sending(\.view.sheetDetentChanged)
        )
        .presentationDragIndicator(.visible)
    }

    // MARK: - Sections

    /// The whole setup on one scrolling screen, with Start pinned below it.
    private var setupContent: some View {
        GeometryReader { proxy in
            let barsHeight = proxy.safeAreaInsets.top + startBarHeight
            ScrollView {
                setupSections
                    .onGeometryChange(for: CGFloat.self) { sections in
                        (sections.size.height + barsHeight).rounded(.up)
                    } action: { height in
                        send(.setupHeightChanged(height))
                    }
                    .frame(minHeight: store.isSheetExpanded ? proxy.size.height : nil)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaBar(edge: .bottom, spacing: 0) {
            startButton
        }
        .animation(.snappy, value: store.selectedDevice)
        .animation(.snappy, value: store.isSheetExpanded)
    }

    /// Both choices; the spacers share out the free height of the full sheet.
    private var setupSections: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            activitySection
            Spacer(minLength: sourcesGap)
            heartRateSection
            Spacer(minLength: 8)
        }
    }

    /// The wheel of activities; a plan leaves a single tile.
    private var activitySection: some View {
        ActivityWheel(
            selection: $store.selectedWorkout.sending(\.view.workoutSelected),
            workouts: store.workoutOptions,
            isLarge: store.isSheetExpanded
        )
    }

    /// The heart-rate sources, then a hint about the picked one.
    private var heartRateSection: some View {
        VStack(spacing: 12) {
            heartRateSources
            heartRateHintRow
        }
    }

    /// Sources in a row that scrolls sideways once large text makes it too wide.
    private var heartRateSources: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 8) {
                ForEach(store.deviceOptions, id: \.self) { device in
                    heartRateTile(device)
                }
            }
            .padding(.horizontal)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .scrollClipDisabled()
        .defaultScrollAnchor(.center, for: .alignment)
    }

    /// One line kept free for the hint, so picking a source moves nothing.
    private var heartRateHintRow: some View {
        ZStack(alignment: .top) {
            hintText(emptyHint)
                .hidden()
            if let heartRateHint {
                hintText(heartRateHint)
                    .id(heartRateHint)
                    .transition(.opacity)
            }
        }
        .padding(.horizontal)
        .animation(.snappy, value: heartRateHint)
    }

    // MARK: - Buttons

    /// One heart-rate source to pick.
    private func heartRateTile(_ device: DeviceOption) -> some View {
        HeartRateSourceTile(
            device: device,
            title: deviceTitle(device),
            isSelected: store.selectedDevice == device,
            status: status(of: device),
            statusTitle: status(of: device).map(statusTitle) ?? "",
            isLarge: store.isSheetExpanded,
            onSelect: { send(.deviceSelected(device)) }
        )
    }

    /// Opens the Bluetooth screen inside the sheet.
    private var findSensorButton: some View {
        Button {
            send(.scanningBluetoothButtonTapped)
        } label: {
            Image(systemName: "antenna.radiowaves.left.and.right")
        }
        .accessibilityLabel(findSensorTitle)
    }

    /// The only prominent action of the screen.
    private var startButton: some View {
        StartWorkoutButton(
            isEnabled: store.canStart,
            onStart: { send(.startButtonTapped) }
        )
        .frame(maxWidth: .infinity)
        .padding(.vertical, startBarPadding)
    }

    /// Closes the sheet without remembering the choice.
    private var closeButton: some View {
        Button {
            send(.closeButtonTapped)
        } label: {
            Image(systemName: "xmark")
        }
        .accessibilityLabel(closeTitle)
    }

    // MARK: - Implementation

    /// Gap between the name of the activity and the sources.
    private let sourcesGap: CGFloat = 24

    /// Space above and below the start button.
    private let startBarPadding: CGFloat = 8

    /// Height of the bar with the start button.
    private var startBarHeight: CGFloat {
        StartWorkoutButton.diameter + 2 * startBarPadding
    }

    /// State to mark on a source; only the picked one is marked.
    private func status(of device: DeviceOption) -> HeartRateSourceStatus? {
        store.selectedDevice == device ? store.selectedDeviceStatus : nil
    }

    /// Explanation under the sources.
    private func hintText(_ hint: String) -> some View {
        Text(hint)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Text

    /// Localized name of the source's state.
    private func statusTitle(_ status: HeartRateSourceStatus) -> String {
        switch status {
        case .connected:
            String(localized: "connected", bundle: .main)
        case .disconnected:
            String(localized: "disconnected", bundle: .main)
        case .paired:
            String(localized: "paired", bundle: .main)
        case .notPaired:
            String(localized: "not paired", bundle: .main)
        }
    }

    /// Localized name of a heart-rate source.
    private func deviceTitle(_ device: DeviceOption) -> String {
        switch device {
        case .watch:
            String(localized: "Apple Watch", bundle: .main)
        case .hrBelt:
            String(localized: "HR belt", bundle: .main)
        case .airPods:
            String(localized: "AirPods", bundle: .main)
        case .iphone, .mirror:
            String(localized: "Other sensor", bundle: .main)
        }
    }

    /// What the user should know about the picked source before starting; `nil` when there is nothing to add.
    private var heartRateHint: String? {
        switch store.selectedDevice {
        case .airPods:
            String(localized: "Works only with AirPods Pro 3", bundle: .main)
        case .iphone:
            String(localized: "Turn on heart rate broadcasting on the device", bundle: .main)
        case .watch, .hrBelt, .mirror, nil:
            store.selectedDeviceStatus.flatMap(statusHint)
        }
    }

    /// Words for the state of the watch or the belt; `nil` when the belt is connected.
    private func statusHint(_ status: HeartRateSourceStatus) -> String? {
        switch status {
        case .disconnected:
            String(localized: "HR belt is not connected", bundle: .main)
        case .notPaired:
            String(localized: "Apple Watch is not paired", bundle: .main)
        case .paired:
            String(localized: "Watch paired. Put it on before you start", bundle: .main)
        case .connected:
            nil
        }
    }

    /// Holds the height of the hint line while there is no hint.
    private let emptyHint = " "

    /// Title of the sheet.
    private let navigationTitle = String(localized: "New workout", bundle: .main)

    /// VoiceOver label of the button that opens the Bluetooth screen.
    private let findSensorTitle = String(localized: "Find a heart rate sensor", bundle: .main)

    /// VoiceOver label of the close button.
    private let closeTitle = String(localized: "Close", bundle: .main)
}
