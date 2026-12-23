//
//  ActivityWheel.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 22/12/2026.
//

import SharedModels
import SwiftUI

/// Activities on an arc; the one resting in the centre is the picked one.
struct ActivityWheel: View {

    // MARK: - Properties

    /// The picked activity, always the centred tile.
    @Binding var selection: WorkoutType?

    /// Activities in the order they sit on the wheel.
    let workouts: [WorkoutType]

    /// Whether the wheel has the room of the full-height sheet.
    let isLarge: Bool

    // MARK: - Body

    var body: some View {
        if isAdjustable {
            wheelWithName
                .accessibilityAdjustableAction { direction in
                    adjustSelection(direction)
                }
        } else {
            wheelWithName
        }
    }

    // MARK: - Sections

    /// One VoiceOver element, because moving focus between tiles would scroll the wheel and change the choice.
    private var wheelWithName: some View {
        ZStack(alignment: .top) {
            wheelArea
            selectionName
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityTitle)
        .accessibilityValue(selection?.title ?? "")
        // Without it the element is as wide as all the tiles and its centre leaves the screen.
        .contentShape(.accessibility, .rect)
    }

    /// The wheel, wide enough to take swipes across the whole sheet even when scaled down.
    private var wheelArea: some View {
        GeometryReader { proxy in
            if proxy.size.width > 0 {
                wheel(width: proxy.size.width / compactScale)
                    .frame(width: proxy.size.width / compactScale)
                    .frame(width: proxy.size.width)
            }
        }
        .frame(height: wheelHeight)
        .scaleEffect(scale, anchor: .top)
        .frame(height: wheelHeight * scale, alignment: .top)
    }

    /// The scrolling row; the side margins let the first and the last tile reach the centre.
    private func wheel(width: CGFloat) -> some View {
        ScrollView(.horizontal) {
            HStack(spacing: tileSpacing) {
                ForEach(workouts) { workout in
                    tile(workout, wheelWidth: width)
                }
            }
            .scrollTargetLayout()
            .frame(height: wheelHeight, alignment: .top)
        }
        .contentMargins(.horizontal, max(0, (width - tileSize) / 2), for: .scrollContent)
        .scrollPosition(id: $selection, anchor: .center)
        .defaultScrollAnchor(openingAnchor, for: .initialOffset)
        .scrollTargetBehavior(.viewAligned)
        .scrollIndicators(.hidden)
        .scrollDisabled(!isAdjustable)
        .allowsHitTesting(isAdjustable)
        .scrollClipDisabled()
        .coordinateSpace(.named(wheelSpace))
    }

    /// One activity, lowered and shrunk away from the centre; only the direct neighbours stay visible.
    private func tile(_ workout: WorkoutType, wheelWidth: CGFloat) -> some View {
        Button {
            workoutTapped(workout)
        } label: {
            tileIcon(workout)
        }
        .buttonStyle(.plain)
        .visualEffect { [tileSize, tileSpacing, wheelSpace] content, proxy in
            let offset = proxy.frame(in: .named(wheelSpace)).midX - wheelWidth / 2
            let steps = abs(offset) / (tileSize + tileSpacing)
            return content
                .scaleEffect(max(0.6, 1 - steps * 0.16))
                .offset(y: min(steps * steps * 18, 80))
                .opacity(max(0, 1 - steps * steps * 0.3))
        }
    }

    // MARK: - Actions

    /// Brings the tapped activity to the centre.
    private func workoutTapped(_ workout: WorkoutType) {
        withAnimation(.snappy) {
            selection = workout
        }
    }

    /// Moves the wheel by one tile on a VoiceOver swipe up or down.
    private func adjustSelection(_ direction: AccessibilityAdjustmentDirection) {
        guard let index = workouts.firstIndex(where: { $0 == selection }) else { return }
        let target = direction == .increment ? index + 1 : index - 1
        guard workouts.indices.contains(target) else { return }
        workoutTapped(workouts[target])
    }

    // MARK: - Implementation

    /// Whether there is anything to choose from; a plan leaves one fixed tile.
    private var isAdjustable: Bool {
        workouts.count > 1
    }

    /// Name in the hollow of the arc.
    private var selectionName: some View {
        Text(selection?.title ?? "")
            .font(isLarge ? .title2.bold() : .headline)
            .contentTransition(.opacity)
            .animation(.snappy, value: selection)
            .padding(.top, tileSize * scale + nameSpacing)
            .allowsHitTesting(false)
    }

    /// Share of the scrollable width at which the picked activity is centred.
    private var openingAnchor: UnitPoint {
        guard workouts.count > 1, let index = workouts.firstIndex(where: { $0 == selection }) else { return .center }
        return UnitPoint(x: CGFloat(index) / CGFloat(workouts.count - 1), y: 0.5)
    }

    /// Glass circle with the activity's symbol, pink when picked.
    private func tileIcon(_ workout: WorkoutType) -> some View {
        Image(systemName: workout.iconName)
            .font(.system(size: 46))
            .foregroundStyle(selection == workout ? Color.pink : Color.secondary)
            .frame(width: tileSize, height: tileSize)
            .glassEffect(.regular.interactive(), in: .circle)
            .contentShape(.circle)
            .animation(.snappy, value: selection)
    }

    /// VoiceOver label of the wheel.
    private let accessibilityTitle = String(localized: "Activity", bundle: .main)

    /// Size of the whole wheel; scaling keeps the scroll offset, so resizing the sheet cannot change the choice.
    private var scale: CGFloat {
        isLarge ? 1 : compactScale
    }

    /// Size of the wheel in the half-height sheet.
    private let compactScale: CGFloat = 0.6

    /// Diameter of a tile before scaling.
    private let tileSize: CGFloat = 120

    /// Gap between neighbouring tiles before scaling.
    private let tileSpacing: CGFloat = 10

    /// Gap between the centred tile and its name.
    private let nameSpacing: CGFloat = 4

    /// Tile plus the drop of the arc within the visible width, before scaling.
    private let wheelHeight: CGFloat = 170

    /// Name of the space the distance from the centre is measured in.
    private let wheelSpace = "activityWheel"
}

// MARK: - Preview

#Preview("Activity wheel") {
    @Previewable @State var selection: WorkoutType? = .cross
    ActivityWheel(selection: $selection, workouts: WorkoutType.allCases, isLarge: false)
}
