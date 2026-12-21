//
//  ExerciseNameLabel.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 19/12/2026.
//

import Foundation

/// A board can write a label after a movement: "Clean and Jerk - Grace", "Thrusters (Fran)".
enum ExerciseNameLabel {

    /// Spaced dashes only, so hyphenated movements ("pull-ups") are never cut.
    private static let dashSeparators = [" - ", " – ", " — "]

    /// Splits "movement - label" or "movement (label)" into its parts; nil when there is no label.
    static func split(_ rawName: String) -> (head: String, label: String)? {
        let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        for separator in dashSeparators {
            if let range = name.range(of: separator) {
                return parts(head: name[..<range.lowerBound], label: name[range.upperBound...])
            }
        }
        guard name.hasSuffix(")"), let open = name.range(of: " (", options: .backwards) else { return nil }
        return parts(head: name[..<open.lowerBound], label: name[open.upperBound...].dropLast())
    }

    /// Both parts trimmed; nil when either of them is empty.
    private static func parts(head: Substring, label: Substring) -> (head: String, label: String)? {
        let trimmedHead = head.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLabel = label.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedHead.isEmpty, !trimmedLabel.isEmpty else { return nil }
        return (trimmedHead, trimmedLabel)
    }
}
