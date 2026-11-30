//
//  ScannedBoardBuilders.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba on 28/11/2026.
//

import Foundation
import Testing

@testable import SharedModels

/// Builds one-section scanned boards and runs them through the mapper for the golden tests.
enum ScannedBoardBuilders {

    /// A workout section with only the fields the mapper tests vary.
    static func section(
        kind: ScannedSectionKind = .strength,
        format: ScannedSectionFormat = .none,
        timeCapMin: Double = 0,
        roundCount: Int = 0,
        repScheme: [Int] = [],
        notes: String = "",
        movements: [ScannedMovement]
    ) -> ScannedSection {
        ScannedSection(
            kind: kind,
            format: format,
            timeCapMin: timeCapMin,
            roundCount: roundCount,
            repScheme: repScheme,
            notes: notes,
            movements: movements
        )
    }

    /// The first workout block the mapper builds from a board holding only this section.
    static func workout(_ scanned: ScannedSection) throws -> WorkoutSessionNew {
        let board = ScannedBoard(boardKind: .wodDay, title: "Test board", activity: "crossTraining", sections: [scanned])
        let session = board.toTrainingSession(scanDate: Date(timeIntervalSince1970: 0))
        return try #require(session.workouts.first)
    }

    /// The first exercise of a section built around this single movement.
    static func exercise(
        _ movement: ScannedMovement,
        kind: ScannedSectionKind = .strength,
        format: ScannedSectionFormat = .none,
        repScheme: [Int] = []
    ) throws -> ExerciseSession {
        let built = try workout(section(kind: kind, format: format, repScheme: repScheme, movements: [movement]))
        return try #require(built.exercises.first)
    }
}
