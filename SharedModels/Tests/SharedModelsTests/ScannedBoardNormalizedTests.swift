//
//  ScannedBoardNormalizedTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba on 28/11/2026.
//

import Testing

@testable import SharedModels

/// Golden specification of `ScannedBoard.normalized()`: the two things the reader writes
/// twice (a ladder together with a round count, a repeated block name) and the fix list
/// it reports per workout section.
@Suite("Scanned board normalization")
struct ScannedBoardNormalizedTests {

    // MARK: - Nothing to fix

    @Test("A clean board comes back unchanged with no fixes")
    func cleanBoardIsUntouched() {
        let board = Self.board([
            Self.section(.strength, name: "Back Squat"),
            Self.section(.conditioning, name: "WOD", format: .amrap, timeCapMin: 12),
        ])

        let result = board.normalized()

        #expect(result.board == board)
        #expect(result.fixes.isEmpty)
    }

    @Test("Board-level fields survive normalization")
    func boardFieldsSurvive() {
        let board = ScannedBoard(
            boardKind: .mixed,
            title: "Saturday",
            activity: "functionalStrengthTraining",
            classTimeCapMin: 60,
            sections: [Self.section(.conditioning, name: "WOD", format: .forTime, repScheme: [21, 15, 9], roundCount: 3)]
        )

        let result = board.normalized().board

        #expect(result.boardKind == .mixed)
        #expect(result.title == "Saturday")
        #expect(result.activity == "functionalStrengthTraining")
        #expect(result.classTimeCapMin == 60)
    }

    @Test("Normalizing twice finds nothing the second time")
    func normalizationIsIdempotent() {
        let board = Self.board([
            Self.section(.conditioning, name: "WOD", format: .forTime, repScheme: [21, 15, 9], roundCount: 3),
            Self.section(.conditioning, name: "wod", format: .amrap, timeCapMin: 10),
        ])

        let once = board.normalized()
        let twice = once.board.normalized()

        #expect(!once.fixes.isEmpty)
        #expect(twice.board == once.board)
        #expect(twice.fixes.isEmpty)
    }

    // MARK: - Ladder together with a round count

    @Test(
        "A ladder written with a round count drops the round count for For Time and AMRAP",
        arguments: [ScannedSectionFormat.forTime, .amrap]
    )
    func ladderWithRoundsDropsRoundCount(format: ScannedSectionFormat) {
        let board = Self.board([Self.section(.conditioning, name: "WOD", format: format, repScheme: [21, 15, 9], roundCount: 3)])

        let result = board.normalized()

        #expect(result.board.sections[0].roundCount == 0)
        #expect(result.board.sections[0].repScheme == [21, 15, 9])
        #expect(result.fixes.map(\.kind) == [.ladderAndRoundsBothSet])
        #expect(result.fixes.map(\.sectionIndex) == [0])
    }

    @Test(
        "An EMOM or an interval block keeps its round count next to a ladder",
        arguments: [ScannedSectionFormat.emom, .intervals]
    )
    func ladderKeepsRoundCountForTimedCadence(format: ScannedSectionFormat) {
        let board = Self.board([Self.section(.conditioning, name: "WOD", format: format, repScheme: [3, 5, 7], roundCount: 10)])

        let result = board.normalized()

        withKnownIssue("M-B6: roundCount is cleared with any repScheme, whatever the format") {
            #expect(result.board.sections[0].roundCount == 10)
            #expect(result.fixes.isEmpty)
        }
        #expect(result.board.sections[0].repScheme == [3, 5, 7])
    }

    @Test("A round count without a ladder is kept")
    func roundsWithoutLadderAreKept() {
        let board = Self.board([Self.section(.conditioning, name: "WOD", format: .forTime, roundCount: 3)])

        let result = board.normalized()

        #expect(result.board.sections[0].roundCount == 3)
        #expect(result.fixes.isEmpty)
    }

    @Test("A ladder without a round count is kept and reports nothing")
    func ladderWithoutRoundsIsKept() {
        let board = Self.board([Self.section(.conditioning, name: "WOD", format: .forTime, repScheme: [21, 15, 9])])

        let result = board.normalized()

        #expect(result.board == board)
        #expect(result.fixes.isEmpty)
    }

    @Test("An open ladder with a round count loses the round count like a closed one")
    func openLadderLosesRoundCount() {
        let board = Self.board([
            Self.section(.conditioning, name: "WOD", format: .amrap, repScheme: [1, 2, 3], repSchemeContinues: true, roundCount: 5),
        ])

        let result = board.normalized()

        #expect(result.board.sections[0].roundCount == 0)
        #expect(result.board.sections[0].repSchemeContinues)
        #expect(result.fixes.map(\.kind) == [.ladderAndRoundsBothSet])
    }

    @Test("Only the round count changes; every other field of the section is carried over")
    func otherFieldsAreCarriedOver() {
        let movements = [ScannedMovement(name: "Thrusters", rawName: "THRUSTERS 43/30", targetValue: 0, loads: [ScannedLoad(tier: .rx, men: 43, women: 30, unit: .kg)])]
        let original = ScannedSection(
            label: "WOD 1",
            kind: .conditioning,
            name: "Fran",
            format: .forTime,
            timeCapMin: 8,
            everySec: 0,
            workSec: 0,
            restSec: 0,
            roundCount: 3,
            repScheme: [21, 15, 9],
            repSchemeContinues: false,
            runBeforeEachMeters: 400,
            restBetweenRoundsSec: 60,
            writtenDurationMin: 8,
            text: "",
            notes: "scale as needed",
            uncertain: ["timeCapMin"],
            movements: movements,
            sideBlockFirst: nil
        )
        let expected = ScannedSection(
            label: "WOD 1",
            kind: .conditioning,
            name: "Fran",
            format: .forTime,
            timeCapMin: 8,
            roundCount: 0,
            repScheme: [21, 15, 9],
            runBeforeEachMeters: 400,
            restBetweenRoundsSec: 60,
            writtenDurationMin: 8,
            notes: "scale as needed",
            uncertain: ["timeCapMin"],
            movements: movements
        )

        let result = Self.board([original]).normalized().board.sections[0]

        #expect(result == expected)
    }

    // MARK: - Repeated block names

    @Test("A repeated name gets a number appended to every later block")
    func repeatedNamesGetNumbered() {
        let board = Self.board([
            Self.section(.conditioning, name: "WOD", format: .amrap, timeCapMin: 10),
            Self.section(.conditioning, name: "WOD", format: .amrap, timeCapMin: 10),
            Self.section(.conditioning, name: "WOD", format: .amrap, timeCapMin: 10),
        ])

        let result = board.normalized()

        #expect(result.board.sections.map(\.name) == ["WOD", "WOD 2", "WOD 3"])
        #expect(result.fixes.map(\.kind) == [.duplicateBlockName, .duplicateBlockName])
        #expect(result.fixes.map(\.sectionIndex) == [1, 2])
    }

    @Test("Names are compared without regard to case and compared across block kinds")
    func nameComparisonIgnoresCaseAndKind() {
        let board = Self.board([
            Self.section(.strength, name: "Press"),
            Self.section(.accessory, name: "PRESS"),
        ])

        let result = board.normalized()

        #expect(result.board.sections.map(\.name) == ["Press", "PRESS 2"])
        #expect(result.fixes.map(\.sectionIndex) == [1])
    }

    @Test("Blocks without a name are never renamed")
    func emptyNamesAreLeftAlone() {
        let board = Self.board([
            Self.section(.strength, name: ""),
            Self.section(.strength, name: ""),
        ])

        let result = board.normalized()

        #expect(result.board.sections.map(\.name) == ["", ""])
        #expect(result.fixes.isEmpty)
    }

    @Test("A ladder fix and a name fix on one block are both reported, ladder first")
    func bothFixesOnOneBlock() {
        let board = Self.board([
            Self.section(.conditioning, name: "WOD", format: .amrap, timeCapMin: 10),
            Self.section(.conditioning, name: "WOD", format: .forTime, repScheme: [21, 15, 9], roundCount: 3),
        ])

        let result = board.normalized()

        #expect(result.fixes.map(\.sectionIndex) == [1, 1])
        #expect(result.fixes.map(\.kind) == [.ladderAndRoundsBothSet, .duplicateBlockName])
        #expect(result.board.sections[1].name == "WOD 2")
        #expect(result.board.sections[1].roundCount == 0)
    }

    // MARK: - Warm-up and cool-down

    @Test("Warm-up and cool-down sections pass through and do not shift fix indexes or name counts")
    func sideSectionsAreSkipped() {
        let warmup = ScannedSection(kind: .warmup, name: "WOD", roundCount: 2, repScheme: [10, 5], text: "jog")
        let cooldown = ScannedSection(kind: .cooldown, name: "WOD", text: "stretch")
        let board = Self.board([
            warmup,
            Self.section(.conditioning, name: "WOD", format: .forTime, repScheme: [21, 15, 9], roundCount: 3),
            cooldown,
        ])

        let result = board.normalized()

        #expect(result.board.sections[0] == warmup)
        #expect(result.board.sections[2] == cooldown)
        #expect(result.board.sections[1].name == "WOD")
        #expect(result.fixes.map(\.sectionIndex) == [0])
        #expect(result.fixes.map(\.kind) == [.ladderAndRoundsBothSet])
    }

    // MARK: - Builders

    /// Board around the given sections.
    private static func board(_ sections: [ScannedSection]) -> ScannedBoard {
        ScannedBoard(boardKind: .mixed, title: "Friday", activity: "crossTraining", sections: sections)
    }

    /// Workout section with a single movement so the board is a valid one.
    private static func section(
        _ kind: ScannedSectionKind,
        name: String,
        format: ScannedSectionFormat = .none,
        timeCapMin: Double = 0,
        repScheme: [Int] = [],
        repSchemeContinues: Bool = false,
        roundCount: Int = 0
    ) -> ScannedSection {
        ScannedSection(
            kind: kind,
            name: name,
            format: format,
            timeCapMin: timeCapMin,
            roundCount: roundCount,
            repScheme: repScheme,
            repSchemeContinues: repSchemeContinues,
            movements: [ScannedMovement(name: "Thrusters", rawName: "Thrusters", targetValue: 10)]
        )
    }
}
