//
//  NightVitalSectionView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import Charts
import SharedModels
import SwiftUI

struct NightVitalSectionView: View {

    // MARK: - Properties

    /// The night picked by dragging over any chart, shared by all sections.
    @Binding var selectedDate: Date?

    /// The reading this section shows.
    let reading: NightVitalReading

    // MARK: - Body

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                valueRow
                rangeSection
                chartSection
            }
            .padding(.vertical, 8)
        } label: {
            header
        }
        .styledGroupBox()
    }

    // MARK: - SubViews

    /// The vital sign's icon and name.
    private var header: some View {
        VStack {
            HStack {
                Image(systemName: reading.type.icon)
                    .accessibilityHidden(true)
                Text(reading.type.title)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
            }
            .foregroundColor(.gray)
            .font(.caption)

            Divider()
        }
    }

    /// Last night's value and where it sits against the typical range.
    private var valueRow: some View {
        HStack(alignment: .firstTextBaseline) {
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(reading.valueText)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.primary)
                Text(reading.type.unit)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            statusLabel
        }
    }

    /// The status as a shape, a colour and words.
    private var statusLabel: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Image(systemName: reading.statusIcon)
                .accessibilityHidden(true)
            Text(reading.statusTitle)
                .lineLimit(2)
                .multilineTextAlignment(.trailing)
        }
        .font(.caption)
        .foregroundStyle(reading.statusColor)
    }

    /// The typical-range bar with its numbers; absent until there is a range.
    @ViewBuilder
    private var rangeSection: some View {
        if reading.typicalRange != nil {
            VStack(alignment: .leading, spacing: 6) {
                NightVitalRangeBarView(reading: reading)
                HStack {
                    Text(String(localized: "Typical range", bundle: .main))
                    Spacer()
                    Text(verbatim: reading.rangeText)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
    }

    /// The recent nights against the typical range, when there are enough to draw a line.
    @ViewBuilder
    private var chartSection: some View {
        if let domain = reading.chartDomain(calendar: .current) {
            VStack(alignment: .leading, spacing: 4) {
                Text(String(localized: "Recent nights", bundle: .main))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                chart(in: domain)
            }
        }
    }

    /// One point per night with the typical range behind it; dragging picks a night.
    private func chart(in domain: ClosedRange<Date>) -> some View {
        Chart {
            if let range = reading.typicalRange {
                RectangleMark(
                    xStart: .value("From", domain.lowerBound),
                    xEnd: .value("To", domain.upperBound),
                    yStart: .value("Low", range.lowerBound),
                    yEnd: .value("High", range.upperBound)
                )
                .foregroundStyle(Color.green.opacity(0.2))
            }

            ForEach(reading.nights) { night in
                LineMark(
                    x: .value("Night", night.date, unit: .day),
                    y: .value("Value", night.value)
                )
                .foregroundStyle(Color.secondary.opacity(0.5))
                .lineStyle(StrokeStyle(lineWidth: 1))

                PointMark(
                    x: .value("Night", night.date, unit: .day),
                    y: .value("Value", night.value)
                )
                .symbolSize(night == reading.nights.last ? 70 : 20)
                .foregroundStyle(night == reading.nights.last ? reading.statusColor : Color.secondary)
            }

            if let selected = selectedNight {
                RuleMark(x: .value("Selected", selected.date, unit: .day))
                    .foregroundStyle(Color.secondary.opacity(0.4))
                    .annotation(
                        position: .top,
                        overflowResolution: .init(x: .fit(to: .chart), y: .disabled)
                    ) {
                        selectionLabel(for: selected)
                    }
            }
        }
        .chartXScale(domain: domain)
        .chartYScale(domain: .automatic(includesZero: false))
        .chartXSelection(value: $selectedDate.animation(.easeInOut))
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: 3)) { _ in
                AxisValueLabel(format: .dateTime.day().month(.defaultDigits))
            }
        }
        .frame(height: 160)
    }

    /// The picked night's date and value.
    private func selectionLabel(for night: NightVitalNight) -> some View {
        VStack(spacing: 2) {
            Text(night.date, format: .dateTime.day().month())
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(verbatim: "\(reading.type.formatted(night.value)) \(reading.type.unit)")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.secondarySystemBackground))
                .shadow(color: .secondary.opacity(0.3), radius: 2, x: 1, y: 1)
        )
    }

    // MARK: - Helpers

    /// The night the user picked on a chart, if it is one of this vital sign's nights.
    private var selectedNight: NightVitalNight? {
        selectedDate.flatMap { reading.night(endingOn: $0, calendar: .current) }
    }

}
