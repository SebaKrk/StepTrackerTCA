//
//  RecordsSampleView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 19/12/2026.
//

import SharedModels
import SwiftUI

/// A small PR Board card as the person will meet it: one record filled in, two still empty.
struct RecordsSampleView: View {

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            row(movementId: "back-squat", score: .weight(kilograms: 120))
            hairlineView
            row(movementId: "deadlift", score: nil)
            hairlineView
            row(movementId: "fran", score: nil)
        }
        .padding(14)
        .prCard()
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    // MARK: - SubView

    /// One movement with its record, or an empty dashed pill when nothing is entered yet.
    private func row(movementId: String, score: PRScoreValue?) -> some View {
        HStack(spacing: 10) {
            nameView(movementId: movementId, hasScore: score != nil)
            Spacer(minLength: 8)
            scorePillView(score: score)
            chevronView
        }
        .padding(.vertical, 11)
    }

    /// The movement name, bold once it has a record.
    private func nameView(movementId: String, hasScore: Bool) -> some View {
        Text(verbatim: PRCatalog.movement(id: movementId)?.name ?? movementId)
            .font(.subheadline.weight(hasScore ? .semibold : .regular))
            .foregroundStyle(hasScore ? PRBoardPalette.ink : PRBoardPalette.inkSecondary)
    }

    /// The filled pill with the record, or the dashed one that asks for it.
    @ViewBuilder
    private func scorePillView(score: PRScoreValue?) -> some View {
        if let score {
            Text(verbatim: PRScoreFormatter.string(for: score))
                .font(.subheadline.weight(.bold))
                .foregroundStyle(PRBoardPalette.mint)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(PRBoardPalette.mint.opacity(0.14), in: .rect(cornerRadius: 9))
        } else {
            Text(emptyPillText)
                .font(.footnote)
                .foregroundStyle(PRBoardPalette.inkTertiary)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(emptyPillBorderView)
        }
    }

    /// The dashed outline of an empty pill.
    private var emptyPillBorderView: some View {
        RoundedRectangle(cornerRadius: 9)
            .strokeBorder(
                Color.white.opacity(0.14),
                style: StrokeStyle(lineWidth: 1.5, dash: [4, 3])
            )
    }

    /// The thin line between two rows.
    private var hairlineView: some View {
        Rectangle()
            .fill(PRBoardPalette.hairline)
            .frame(height: 1)
    }

    /// The arrow at the end of a row.
    private var chevronView: some View {
        Image(systemName: "chevron.right")
            .font(.caption)
            .foregroundStyle(PRBoardPalette.inkTertiary)
    }

    // MARK: - Text

    /// What an empty pill says, the same words as on the PR Board.
    private var emptyPillText: String {
        String(localized: "enter result")
    }
}

// MARK: - Preview

#Preview {
    RecordsSampleView()
        .padding()
        .preferredColorScheme(.dark)
}
