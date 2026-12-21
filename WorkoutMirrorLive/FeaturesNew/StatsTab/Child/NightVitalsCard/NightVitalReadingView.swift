//
//  NightVitalReadingView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import SharedModels
import SwiftUI

struct NightVitalReadingView: View {

    // MARK: - Properties

    /// The reading this view shows.
    let reading: NightVitalReading

    // MARK: - Body

    var body: some View {
        VStack(spacing: 4) {
            typeIcon
            valueLabel
            statusLabel
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(reading.type.title)
        .accessibilityValue(spokenValue)
    }

    // MARK: - SubViews

    /// The vital sign's icon.
    private var typeIcon: some View {
        Image(systemName: reading.type.icon)
            .font(.caption)
            .foregroundStyle(.secondary)
    }

    /// Last night's value with its unit.
    private var valueLabel: some View {
        HStack(alignment: .firstTextBaseline, spacing: 2) {
            Text(reading.valueText)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
                .contentTransition(.numericText(value: reading.value ?? 0))
                .animation(.snappy(duration: 0.3), value: reading.value)
            Text(reading.type.unit)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }

    /// Where the value sits against the typical range, as a shape, a colour and a short word.
    private var statusLabel: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Image(systemName: reading.statusIcon)
                .contentTransition(.symbolEffect(.replace))
            if let word = reading.statusWord {
                Text(word)
                    .lineLimit(1)
            }
        }
        .font(.caption)
        .foregroundStyle(reading.statusColor)
        .animation(.snappy(duration: 0.3), value: reading.status)
    }

    // MARK: - Helpers

    /// Value, status and the typical range in one sentence for VoiceOver.
    private var spokenValue: String {
        var parts: [String] = []

        if reading.value != nil {
            parts.append("\(reading.valueText) \(reading.type.unit)")
        }

        parts.append(reading.statusTitle)

        if reading.value != nil, let range = reading.typicalRange {
            parts.append("\(reading.type.formatted(range.lowerBound))–\(reading.type.formatted(range.upperBound))")
        }

        return parts.joined(separator: ", ")
    }

}
