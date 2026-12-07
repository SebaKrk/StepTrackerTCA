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
            }
            .navigationTitle(sheetTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    closeButton
                }
                ToolbarItem(placement: .confirmationAction) {
                    if store.isApplied {
                        revertButton
                    } else {
                        applyButton
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - Sections

    /// One movement: the record it is measured against, then its converted rows.
    private func ladderSection(_ ladder: PercentLadder) -> some View {
        Section {
            recordRow(ladder)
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

    /// The record with its date, or why there is nothing to convert from.
    @ViewBuilder
    private func recordRow(_ ladder: PercentLadder) -> some View {
        if let record = ladder.recordKilograms {
            VStack(alignment: .leading, spacing: 2) {
                Text(recordTitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(formatted(record)) kg")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .monospacedDigit()
                if let date = ladder.recordDate {
                    Text(recordDateText(date))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        } else {
            Label(missingRecordText(ladder), systemImage: "trophy")
                .font(.subheadline)
                .foregroundStyle(.secondary)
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

    private var revertButton: some View {
        Button(String(localized: "Undo", bundle: .main), role: .destructive) {
            send(.revertTapped)
        }
    }

    // MARK: - Helpers

    private var sheetTitle: String {
        String(localized: "Conversion to kg", bundle: .main)
    }

    private var recordTitle: String {
        String(localized: "Your record", bundle: .main)
    }

    private var explanationText: String {
        String(localized: "Kilograms are the plan's percent of your record, rounded to 2.5 kg.", bundle: .main)
    }

    private func recordDateText(_ date: Date) -> String {
        String(localized: "from \(date.formatted(date: .long, time: .omitted))", bundle: .main)
    }

    private func missingRecordText(_ ladder: PercentLadder) -> String {
        ladder.canHoldRecord
            ? String(localized: "Add a record to convert the percentages to kilograms.", bundle: .main)
            : String(localized: "This movement has no record to convert from.", bundle: .main)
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
            canHoldRecord: true,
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
            canHoldRecord: true,
            rows: [PercentLadderRow(id: 0, setIndex: nil, reps: nil, percent: 70, kilograms: nil)]
        )
    ]
    PercentLadderView(
        store: Store(initialState: PercentLadderFeature.State(ladders: ladders, isApplied: false)) {
            PercentLadderFeature()
        }
    )
}
