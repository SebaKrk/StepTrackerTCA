//
//  NightVitalRangeBarView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 20/12/2026.
//

import SharedModels
import SwiftUI

struct NightVitalRangeBarView: View {

    // MARK: - Properties

    /// The reading whose place against its typical range the bar shows.
    let reading: NightVitalReading

    /// Height of the row that holds the value capsule, scaled with the text it carries.
    @ScaledMetric(relativeTo: .caption) private var capsuleHeight: CGFloat = 22

    /// Height of the row that holds the axis labels, scaled with the text they carry.
    @ScaledMetric(relativeTo: .caption2) private var labelHeight: CGFloat = 14

    // MARK: - Body

    var body: some View {
        Canvas { context, size in
            drawBar(in: &context, size: size)
            drawAxis(in: &context, size: size)
            drawValue(in: &context, size: size)
        }
        .frame(height: capsuleHeight + Layout.labelOffset + labelHeight)
        .accessibilityHidden(true)
    }

    // MARK: - Drawing

    /// Draws the bar and, on it, the typical-range zone.
    private func drawBar(in context: inout GraphicsContext, size: CGSize) {
        let bar = CGRect(
            x: 0,
            y: (capsuleHeight - Layout.barHeight) / 2,
            width: size.width,
            height: Layout.barHeight
        )

        let barPath = Path(roundedRect: bar, cornerRadius: bar.height / 2)

        // Orange below the zone and mint above it, the colours of the matching statuses.
        context.fill(barPath, with: .color(.orange.opacity(0.3)))

        guard let zone = reading.axisZone else { return }

        var aboveZone = context
        aboveZone.clip(to: barPath)
        aboveZone.fill(
            Path(CGRect(
                x: size.width * zone.upperBound,
                y: bar.minY,
                width: size.width * (1 - zone.upperBound),
                height: bar.height
            )),
            with: .color(.mint.opacity(0.3))
        )

        let zoneRect = CGRect(
            x: size.width * zone.lowerBound,
            y: bar.minY,
            width: size.width * (zone.upperBound - zone.lowerBound),
            height: bar.height
        )

        context.fill(Path(roundedRect: zoneRect, cornerRadius: zoneRect.height / 2), with: .color(.green.opacity(0.55)))
    }

    /// Draws a short mark and a number under the bar for each axis tick.
    private func drawAxis(in context: inout GraphicsContext, size: CGSize) {
        for tick in reading.axisTicks {
            let x = size.width * tick.fraction
            let markTop = capsuleHeight + Layout.markOffset

            var mark = Path()
            mark.move(to: CGPoint(x: x, y: markTop))
            mark.addLine(to: CGPoint(x: x, y: markTop + Layout.markLength))
            context.stroke(mark, with: .color(.secondary.opacity(0.6)), lineWidth: 1)

            let label = context.resolve(Text(verbatim: tick.label).font(.caption2).foregroundStyle(Color.secondary))
            let halfWidth = label.measure(in: size).width / 2

            // The mark keeps its true place; only the number is kept inside the bar's width.
            let labelX = min(max(x, halfWidth), size.width - halfWidth)

            context.draw(label, at: CGPoint(x: labelX, y: capsuleHeight + Layout.labelOffset), anchor: .top)
        }
    }

    /// Draws last night's value as a capsule on the bar, coloured by status.
    private func drawValue(in context: inout GraphicsContext, size: CGSize) {
        guard let value = reading.value, let fraction = reading.axisFraction(of: value) else { return }

        let text = context.resolve(
            Text(verbatim: reading.type.formatted(value))
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.white)
        )
        let width = max(text.measure(in: size).width + 2 * Layout.capsulePadding, capsuleHeight)
        let centerX = min(max(size.width * fraction, width / 2), size.width - width / 2)
        let capsule = CGRect(x: centerX - width / 2, y: 0, width: width, height: capsuleHeight)
        let shape = Path(roundedRect: capsule, cornerRadius: capsule.height / 2)

        context.fill(shape, with: .color(reading.statusColor))
        context.draw(text, at: CGPoint(x: capsule.midX, y: capsule.midY), anchor: .center)
    }

    // MARK: - Helpers

    /// Fixed distances: the bar is a graphic, so only the text rows follow the text size.
    private enum Layout {

        /// Height of the bar.
        static let barHeight: CGFloat = 8

        /// Space left and right of the value inside the capsule.
        static let capsulePadding: CGFloat = 8

        /// Gap between the capsule row and the top of an axis mark.
        static let markOffset: CGFloat = 2

        /// Length of an axis mark.
        static let markLength: CGFloat = 4

        /// Gap between the capsule row and the top of an axis number.
        static let labelOffset: CGFloat = 8
    }

}

// MARK: - Preview

#Preview("Within, above and below") {
    VStack(spacing: 8) {
        NightVitalRangeBarView(
            reading: NightVitalReading(type: .respiratoryRate, value: 15.4, typicalRange: 14.8...16.1)
        )
        NightVitalRangeBarView(
            reading: NightVitalReading(type: .respiratoryRate, value: 17.2, typicalRange: 14.8...16.1)
        )
        NightVitalRangeBarView(
            reading: NightVitalReading(type: .wristTemperature, value: 35.9, typicalRange: 35.7...36.3)
        )
        NightVitalRangeBarView(
            reading: NightVitalReading(type: .wristTemperature, value: 35.2, typicalRange: 35.7...36.3)
        )
        NightVitalRangeBarView(
            reading: NightVitalReading(type: .oxygenSaturation, value: 99, typicalRange: 96...100)
        )
        NightVitalRangeBarView(
            reading: NightVitalReading(type: .oxygenSaturation, value: 94, typicalRange: 96...100)
        )
    }
    .padding()
}
