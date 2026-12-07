//
//  PercentLadderView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 07/12/2026.
//

import ComposableArchitecture
import SharedModels
import SwiftUI

@ViewAction(for: PercentLadderFeature.self)
struct PercentLadderView: View {

    // MARK: - Properties

    /// Store of the conversion sheet.
    let store: StoreOf<PercentLadderFeature>

    // MARK: - Body

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.ladders) { ladder in
                    ladderSection(ladder)
                }
                explanationSection
                if store.hasApplied {
                    revertSection
                }
            }
            .animation(.default, value: store.ladders)
            .navigationTitle(sheetTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    closeButton
                }
                ToolbarItem(placement: .confirmationAction) {
                    applyButton
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - Sections

    /// One movement: the weight it is counted from, then its converted rows.
    private func ladderSection(_ ladder: PercentLadder) -> some View {
        Section {
            baseRow(ladder)
            rowsGrid(ladder)
        } header: {
            Text(ladder.exerciseName)
        }
    }

    /// Says once how the kilograms are derived.
    private var explanationSection: some View {
        Section {
        } footer: {
            Text(explanationText)
                .font(.caption)
        }
    }

    // MARK: - Rows

    /// The weight the rows are counted from, moved in loadable steps.
    private func baseRow(_ ladder: PercentLadder) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(baseTitle)
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack {
                Text(baseText(ladder))
                    .font(.title2)
                    .fontWeight(.semibold)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                Spacer()
                Stepper(
                    baseTitle,
                    value: baseBinding(ladder),
                    in: PercentLadderBuilder.roundingStep...500,
                    step: PercentLadderBuilder.roundingStep
                )
                .labelsHidden()
            }
            baseCaption(ladder)
        }
    }

    /// Where the base comes from: the record, a correction of it, or the athlete's own pick.
    @ViewBuilder
    private func baseCaption(_ ladder: PercentLadder) -> some View {
        if let record = ladder.recordKilograms {
            if ladder.baseKilograms == record {
                Text(recordCaption(ladder))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                HStack(spacing: 6) {
                    Text(String(localized: "Your record: \(formatted(record)) kg", bundle: .main))
                        .foregroundStyle(.secondary)
                    Button(String(localized: "Back to record", bundle: .main)) {
                        send(.backToRecordTapped(exerciseId: ladder.id))
                    }
                    .buttonStyle(.borderless)
                }
                .font(.caption)
            }
        } else {
            Text(String(localized: "No record. Set the weight you take as 100%.", bundle: .main))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    /// Takes the applied kilograms off the plan card.
    private var revertSection: some View {
        Section {
            Button(String(localized: "Remove from the plan card", bundle: .main), role: .destructive) {
                send(.revertTapped)
            }
        }
    }

    /// All rows in one grid so counts, percentages and kilograms line up.
    private func rowsGrid(_ ladder: PercentLadder) -> some View {
        Grid(alignment: .trailing, horizontalSpacing: 12, verticalSpacing: 6) {
            ForEach(ladder.rows) { row in
                GridRow {
                    Text(rowLabel(row))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(countText(row))
                        .foregroundStyle(.primary)
                    Text(verbatim: "\(formatted(row.percent))%")
                        .foregroundStyle(.blue)
                    Text(kilogramsText(row))
                        .fontWeight(.semibold)
                        .contentTransition(.numericText())
                        .foregroundStyle(row.kilograms == nil ? .secondary : .primary)
                }
            }
        }
        .font(.subheadline)
        .monospacedDigit()
    }

    // MARK: - Buttons

    private var closeButton: some View {
        Button {
            send(.closeTapped)
        } label: {
            Image(systemName: "xmark")
        }
        .accessibilityLabel(String(localized: "Close", bundle: .main))
    }

    private var applyButton: some View {
        Button(String(localized: "Apply", bundle: .main)) {
            send(.applyTapped)
        }
        .disabled(!store.canApply)
    }

    // MARK: - Helpers

    private var sheetTitle: String {
        String(localized: "Conversion to kg", bundle: .main)
    }

    private var baseTitle: String {
        String(localized: "Count from", bundle: .main)
    }

    private func baseText(_ ladder: PercentLadder) -> String {
        guard let base = ladder.baseKilograms else { return "–" }
        return "\(formatted(base)) kg"
    }

    /// Reads the base for the stepper and reports every step to the reducer.
    private func baseBinding(_ ladder: PercentLadder) -> Binding<Double> {
        Binding(
            get: { ladder.baseKilograms ?? PercentLadderBuilder.emptyBarKilograms },
            set: { send(.baseChanged(exerciseId: ladder.id, kilograms: $0)) }
        )
    }

    /// "Your record · from 12 November 2026", or just the title when the date is unknown.
    private func recordCaption(_ ladder: PercentLadder) -> String {
        let title = String(localized: "Your record", bundle: .main)
        guard let date = ladder.recordDate else { return title }
        return "\(title) · \(recordDateText(date))"
    }

    private var explanationText: String {
        String(localized: "Kilograms are the plan's percent of the weight above, rounded to 2.5 kg.", bundle: .main)
    }

    private func recordDateText(_ date: Date) -> String {
        String(localized: "from \(date.formatted(date: .long, time: .omitted))", bundle: .main)
    }

    /// "Set 3" for a planned set; empty when the percentage comes from a load tier.
    private func rowLabel(_ row: PercentLadderRow) -> String {
        guard let setIndex = row.setIndex else { return "" }
        return String(localized: "Set \(setIndex + 1)", bundle: .main)
    }

    private func countText(_ row: PercentLadderRow) -> String {
        row.reps.map { "\($0)×" } ?? ""
    }

    /// "52.5 kg", or a dash until the record is known.
    private func kilogramsText(_ row: PercentLadderRow) -> String {
        guard let kilograms = row.kilograms else { return "–" }
        return "\(formatted(kilograms)) kg"
    }

    private func formatted(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...1)))
    }

}

// MARK: - Preview

#Preview {
    let ladders = [
        PercentLadder(
            id: UUID(),
            exerciseName: "Snatch",
            recordKilograms: 75,
            recordDate: .now,
            baseKilograms: 75,
            rows: [
                PercentLadderRow(id: 0, setIndex: 0, reps: 3, percent: 70, kilograms: 52.5),
                PercentLadderRow(id: 1, setIndex: 1, reps: 2, percent: 75, kilograms: 57.5),
                PercentLadderRow(id: 2, setIndex: 2, reps: 1, percent: 80, kilograms: 60)
            ]
        ),
        PercentLadder(
            id: UUID(),
            exerciseName: "Power Clean",
            recordKilograms: nil,
            recordDate: nil,
            baseKilograms: nil,
            rows: [PercentLadderRow(id: 0, setIndex: nil, reps: nil, percent: 70, kilograms: nil)]
        )
    ]
    PercentLadderView(
        store: Store(initialState: PercentLadderFeature.State(ladders: ladders, applied: [:])) {
            PercentLadderFeature()
        }
    )
}
