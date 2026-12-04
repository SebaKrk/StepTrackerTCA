//
//  WorkoutSetupView.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import SharedModels
import SwiftUI

/// The workout type choice between "Start workout" and the countdown.
@ViewAction(for: WorkoutSetupFeature.self)
struct WorkoutSetupView: View {

    // MARK: - Properties

    /// Store of the setup being walked.
    @Bindable var store: StoreOf<WorkoutSetupFeature>

    // MARK: - View

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            workoutTypeStep
        }
    }

    // MARK: - Sections

    /// Workout types one under another, the middle one in focus, then a way out.
    private var workoutTypeStep: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                firstWorkoutTypeSpace
                workoutTypeList
                cancelButton
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned(anchor: .center))
        .scrollIndicators(.hidden)
        .coordinateSpace(.named(pickerSpace))
        // The whole screen is the stage, so the type in focus rests in its true middle.
        .ignoresSafeArea()
    }

    // MARK: - Implementation

    /// Diameter of the workout type circle in focus.
    private var workoutTypeDiameter: CGFloat { 72 }

    /// Share of the screen height one workout type takes; the rest shows its neighbours.
    private var workoutTypeHeightShare: CGFloat { 0.52 }

    /// Share of the screen height above the first and below the last workout type.
    private var workoutTypeEdgeShare: CGFloat { (1 - workoutTypeHeightShare) / 2 }

    /// Empty space above the first type, so it can rest in the middle like the others.
    private var firstWorkoutTypeSpace: some View {
        Color.clear
            .containerRelativeFrame(.vertical) { height, _ in height * workoutTypeEdgeShare }
    }

    /// Every workout type, each one snapping to the middle of the screen.
    private var workoutTypeList: some View {
        ForEach(WorkoutType.allCases) { workoutType in
            workoutTypeButton(workoutType)
        }
    }

    /// Name of the picker's own coordinate space, the ruler the focus is measured on.
    private var pickerSpace: String { "workoutTypePicker" }

    /// One workout type: full size in the middle, smaller and dimmed as it leaves.
    private func workoutTypeButton(_ workoutType: WorkoutType) -> some View {
        GlassIconButton(
            systemImage: workoutType.iconName,
            title: workoutType.title,
            diameter: workoutTypeDiameter
        ) {
            send(.workoutTypeTapped(workoutType))
        }
        .containerRelativeFrame(.vertical) { height, _ in height * workoutTypeHeightShare }
        .visualEffect { content, proxy in
            // Offset from the middle of the screen, as a share of its height: 0 in focus, about 0.5 for a neighbour.
            let pickerHeight = max(proxy.bounds(of: .named(pickerSpace))?.height ?? 1, 1)
            let offset = (proxy.frame(in: .named(pickerSpace)).midY - pickerHeight / 2) / pickerHeight
            let distance = abs(offset)
            // Neighbours shrink towards the type in focus, so they stay in sight above and below it.
            return content
                .scaleEffect(max(0.5, 1 - distance * 0.9), anchor: offset > 0 ? .top : .bottom)
                .opacity(max(0.35, 1 - distance * 1.2))
        }
    }

    /// Leaves the setup without starting anything.
    private var cancelButton: some View {
        Button(role: .cancel) {
            send(.cancelTapped)
        } label: {
            Text(String(localized: "Cancel"))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .buttonStyle(.plain)
        .containerRelativeFrame(.vertical) { height, _ in height * workoutTypeEdgeShare }
    }
}

// MARK: - Preview

#Preview("Workout type") {
    WorkoutSetupView(store: Store(initialState: WorkoutSetupFeature.State()) {
        WorkoutSetupFeature()
    })
}
