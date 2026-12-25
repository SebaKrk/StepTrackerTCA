//
//  HeartRateSourceTile.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 22/12/2026.
//

import SharedModels
import SwiftUI

/// Glass tile of one heart-rate source, pink and marked with its state when picked.
struct HeartRateSourceTile: View {

    // MARK: - Properties

    /// Width of the tile; grows with the text so a name never breaks inside a word.
    @ScaledMetric(relativeTo: .footnote) private var tileWidth: CGFloat = 80

    /// Source shown by the tile.
    let device: DeviceOption

    /// Localized name of the source.
    let title: String

    /// Whether this source is the picked one.
    let isSelected: Bool

    /// State of the source; `nil` when it is not known.
    let status: HeartRateSourceStatus?

    /// Localized name of the state, read by VoiceOver.
    let statusTitle: String

    /// Whether the tile has the room of the full-height sheet.
    let isLarge: Bool

    /// Called when the tile is tapped.
    let onSelect: () -> Void

    // MARK: - Body

    var body: some View {
        Button {
            onSelect()
        } label: {
            VStack(spacing: 6) {
                iconCircle
                name
            }
            .foregroundStyle(isSelected ? Color.pink : Color.secondary)
            .frame(width: tileWidth)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityValue(statusTitle)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(.snappy, value: isSelected)
        .animation(.snappy, value: status)
    }

    // MARK: - Implementation

    /// The source's symbol on a glass circle.
    private var iconCircle: some View {
        icon
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .frame(width: circleSize, height: circleSize)
            .glassEffect(.regular.interactive(), in: .circle)
            .overlay(alignment: .topTrailing) {
                statusBadge
            }
    }

    /// Mark on the edge of the circle, popping in once there is a state worth marking.
    @ViewBuilder
    private var statusBadge: some View {
        if let status, status.hasBadge {
            HeartRateStatusBadge(status: status)
                .offset(x: 4, y: -4)
                .transition(.scale.combined(with: .opacity))
        }
    }

    /// Diameter of the glass circle.
    private var circleSize: CGFloat {
        isLarge ? 64 : 55
    }

    /// Symbol of the source; the belt is drawn, because SF Symbols has none.
    @ViewBuilder
    private var icon: some View {
        switch device {
        case .watch:
            Image(systemName: "applewatch")
        case .hrBelt:
            HRBeltIcon()
        case .airPods:
            Image(systemName: "airpods.pro")
        case .iphone, .mirror:
            Image(systemName: "iphone")
        }
    }

    /// Name under the circle, on two lines when it is long.
    private var name: some View {
        Text(title)
            .font(.footnote)
            .multilineTextAlignment(.center)
            .lineLimit(2)
    }
}

// MARK: - Preview

#Preview("Heart rate sources", traits: .sizeThatFitsLayout) {
    HStack(alignment: .top) {
        HeartRateSourceTile(device: .watch, title: "Apple Watch", isSelected: false, status: nil, statusTitle: "", isLarge: false, onSelect: {})
        HeartRateSourceTile(device: .hrBelt, title: "HR belt", isSelected: true, status: .connected, statusTitle: "connected", isLarge: false, onSelect: {})
        HeartRateSourceTile(device: .airPods, title: "AirPods", isSelected: false, status: nil, statusTitle: "", isLarge: false, onSelect: {})
        HeartRateSourceTile(device: .iphone, title: "Other sensor", isSelected: false, status: nil, statusTitle: "", isLarge: false, onSelect: {})
    }
    .padding()
}
