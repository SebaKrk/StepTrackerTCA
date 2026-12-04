//
//  CodeEntryView.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import SharedModels
import SwiftUI

/// Digit boxes over a compact keypad; sized so the whole of it fits a 41 mm case.
@ViewAction(for: CodeEntryFeature.self)
struct CodeEntryView: View {

    // MARK: - Properties

    /// Store of the code being typed.
    @Bindable var store: StoreOf<CodeEntryFeature>

    // MARK: - View

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                title
                digitBoxes
                keypad
            }
            .padding(.horizontal, 4)
        }
    }

    // MARK: - Sections

    /// One box per digit of the code.
    private var digitBoxes: some View {
        HStack(spacing: 6) {
            ForEach(0..<JoinCode.length, id: \.self) { position in
                digitBox(at: position)
            }
        }
        .animation(.snappy(duration: 0.2), value: store.digits)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(String(localized: "Class code")))
        .accessibilityValue(Text(verbatim: store.digits))
    }

    /// Digits 1–9, then cancel, zero and delete on the last row.
    private var keypad: some View {
        Grid(horizontalSpacing: 4, verticalSpacing: 4) {
            ForEach(Self.digitRows, id: \.self) { digitRow in
                GridRow {
                    ForEach(digitRow, id: \.self) { digit in
                        digitKey(digit)
                    }
                }
            }
            GridRow {
                cancelKey
                digitKey(0)
                deleteKey
            }
        }
    }

    // MARK: - Implementation

    /// Rows of the keypad above the zero row.
    private static let digitRows = [[1, 2, 3], [4, 5, 6], [7, 8, 9]]

    /// Says what to type.
    private var title: some View {
        Text(String(localized: "Class code"))
            .font(.caption2)
            .foregroundStyle(.secondary)
    }

    /// A single box: the typed digit, or empty with a highlight when it is next.
    private func digitBox(at position: Int) -> some View {
        Text(verbatim: digit(at: position))
            .font(.system(.body, design: .rounded).weight(.bold))
            .monospacedDigit()
            .frame(width: 30, height: 26)
            .background(Color.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(position == store.digits.count ? Color.green : Color.clear, lineWidth: 1.5)
            }
    }

    /// The digit typed at a position, or an empty string when not typed yet.
    private func digit(at position: Int) -> String {
        guard position < store.digits.count else { return "" }
        return String(store.digits[store.digits.index(store.digits.startIndex, offsetBy: position)])
    }

    /// One digit key.
    private func digitKey(_ digit: Int) -> some View {
        Button {
            send(.digitTapped(digit))
        } label: {
            keyLabel(Text(verbatim: String(digit)))
        }
        .buttonStyle(.plain)
    }

    /// Backs out of the code entry.
    private var cancelKey: some View {
        Button {
            send(.cancelTapped)
        } label: {
            keyLabel(Text(Image(systemName: "xmark")))
                .foregroundStyle(.secondary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(String(localized: "Cancel")))
    }

    /// Removes the last digit.
    private var deleteKey: some View {
        Button {
            send(.deleteTapped)
        } label: {
            keyLabel(Text(Image(systemName: "delete.left")))
                .foregroundStyle(.secondary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(String(localized: "Delete")))
    }

    /// Shared shape of every key, so all of them are the same size.
    private func keyLabel(_ symbol: Text) -> some View {
        symbol
            .font(.system(.body, design: .rounded).weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 28)
            .background(Color.white.opacity(0.14), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

// MARK: - Preview

#Preview {
    CodeEntryView(store: Store(initialState: CodeEntryFeature.State(digits: "12")) {
        CodeEntryFeature()
    })
}
