//
//  ScannedBoardMapperSideBlocksTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba on 28/11/2026.
//

import Foundation
import Testing

@testable import SharedModels

/// Golden specification of how a scanned warm-up and cool-down become the plan's side blocks:
/// text, written minutes, an optional timed block and the order the board put them in.
///
/// Tests marked with `withKnownIssue` assert the behaviour we want; each one names the
/// finding of the scan diagnostics report it waits for and flips loudly once the code is fixed.
@Suite("Scanned board mapper: warm-up and cool-down")
struct ScannedBoardMapperSideBlocksTests {

    // MARK: - Text and minutes

    @Test("A warm-up keeps its board text and written minutes and has no block")
    func warmUpText() throws {
        let plan = board([side(.warmup, writtenDurationMin: 10, text: "Easy jog, arm circles"), wod()]).toTrainingSession()
        let warmUp = try #require(plan.warmUp)
        #expect(warmUp.goal == .timeLimit)
        #expect(warmUp.time == 10)
        #expect(warmUp.description == "Easy jog, arm circles")
        #expect(warmUp.block == nil)
        #expect(warmUp.order == nil)
    }

    @Test("A cool-down keeps its board text and written minutes and has no block")
    func coolDownText() throws {
        let plan = board([wod(), side(.cooldown, writtenDurationMin: 5, text: "Quad stretch, child's pose")]).toTrainingSession()
        let coolDown = try #require(plan.coolDown)
        #expect(coolDown.goal == .timeLimit)
        #expect(coolDown.time == 5)
        #expect(coolDown.description == "Quad stretch, child's pose")
        #expect(coolDown.block == nil)
        #expect(coolDown.order == nil)
    }

    @Test("Without text the section name stands in for the description", arguments: [ScannedSectionKind.warmup, .cooldown])
    func nameStandsInForText(kind: ScannedSectionKind) throws {
        let plan = board([side(kind, name: "Mobility"), wod()]).toTrainingSession()
        #expect(description(of: kind, in: plan) == "Mobility")
    }

    @Test("Without minutes written the side block has no time", arguments: [ScannedSectionKind.warmup, .cooldown])
    func noMinutesNoTime(kind: ScannedSectionKind) throws {
        let plan = board([side(kind, text: "Jog"), wod()]).toTrainingSession()
        let state = try #require(sideState(of: kind, in: plan))
        #expect(state.time == nil)
    }

    @Test(
        "Written minutes round up to whole minutes",
        arguments: [
            (ScannedSectionKind.warmup, 10.0, 10),
            (.warmup, 7.5, 8),
            (.cooldown, 5.0, 5),
            (.cooldown, 0.5, 1),
        ]
    )
    func minutesRoundUp(kind: ScannedSectionKind, written: Double, expected: Int) throws {
        let plan = board([side(kind, writtenDurationMin: written, text: "Jog"), wod()]).toTrainingSession()
        let state = try #require(sideState(of: kind, in: plan))
        #expect(state.time == expected)
    }

    @Test("A board with no warm-up or cool-down maps to a plan with neither")
    func noSideBlocks() {
        let plan = board([wod()]).toTrainingSession()
        #expect(plan.warmUp == nil)
        #expect(plan.coolDown == nil)
    }

    @Test("Side sections never become workouts")
    func sideSectionsAreNotWorkouts() {
        let plan = board([side(.warmup, text: "Jog"), wod(), wod(), side(.cooldown, text: "Stretch")]).toTrainingSession()
        #expect(plan.workouts.count == 2)
    }

    @Test("A warm-up written after the workouts is still the plan's warm-up")
    func warmUpAtTheEndOfTheBoard() {
        let plan = board([wod(), side(.warmup, writtenDurationMin: 8, text: "Jog")]).toTrainingSession()
        #expect(plan.warmUp?.description == "Jog")
        #expect(plan.warmUp?.time == 8)
    }

    // MARK: - Timed block

    @Test("A warm-up with a tabata becomes a tabata block inside the warm-up")
    func warmUpTabata() throws {
        let section = side(.warmup, name: "Tabata", format: .tabata, workSec: 20, restSec: 10, roundCount: 8, text: "Tabata then mobility", movements: [airSquat])
        let plan = board([section, wod()]).toTrainingSession()
        let block = try #require(plan.warmUp?.block)
        #expect(block.type == .tabata)
        #expect(block.rounds == 8)
        #expect(block.timeCap == 4)
        #expect(block.exercises.count == 1)
        #expect(plan.warmUp?.description == "Tabata then mobility")
    }

    @Test("A cool-down with an AMRAP becomes an AMRAP block with the written cap", arguments: [ScannedSectionKind.warmup, .cooldown])
    func sideAmrapKeepsCap(kind: ScannedSectionKind) throws {
        let section = side(kind, format: .amrap, timeCapMin: 6, text: "Core finisher", movements: [airSquat])
        let plan = board([wod(), section]).toTrainingSession()
        let block = try #require(sideBlock(of: kind, in: plan))
        #expect(block.type == .amrap)
        #expect(block.timeCap == 6)
        #expect(block.rounds == nil)
    }

    @Test("A side AMRAP without a written cap gets the 15 minute default", arguments: [ScannedSectionKind.warmup, .cooldown])
    func sideAmrapWithoutCap(kind: ScannedSectionKind) throws {
        let plan = board([wod(), side(kind, format: .amrap, text: "Drill", movements: [airSquat])]).toTrainingSession()
        let block = try #require(sideBlock(of: kind, in: plan))
        #expect(block.timeCap == 15)
    }

    @Test("A side block keeps all its movements in board order")
    func sideBlockMovements() throws {
        let section = side(.cooldown, format: .forTime, text: "Abs", movements: [airSquat, ScannedMovement(name: "sit-up", targetValue: 20)])
        let plan = board([wod(), section]).toTrainingSession()
        let block = try #require(plan.coolDown?.block)
        #expect(block.type == .forTime)
        #expect(block.timeCap == nil)
        #expect(block.exercises.count == 2)
    }

    @Test("Movements without a format stay text, because the block needs a format to be timed", arguments: [ScannedSectionKind.warmup, .cooldown])
    func movementsWithoutFormatHaveNoBlock(kind: ScannedSectionKind) throws {
        let plan = board([wod(), side(kind, format: .none, text: "10 air squats, 10 push-ups", movements: [airSquat])]).toTrainingSession()
        #expect(sideBlock(of: kind, in: plan) == nil)
        #expect(description(of: kind, in: plan) == "10 air squats, 10 push-ups")
    }

    @Test("A format without movements has nothing to time", arguments: [ScannedSectionKind.warmup, .cooldown])
    func formatWithoutMovementsHasNoBlock(kind: ScannedSectionKind) throws {
        let plan = board([wod(), side(kind, format: .tabata, workSec: 20, restSec: 10, roundCount: 8, text: "Tabata")]).toTrainingSession()
        #expect(sideBlock(of: kind, in: plan) == nil)
        #expect(description(of: kind, in: plan) == "Tabata")
    }

    @Test("A side block counts through the side block's minutes only, never twice")
    func sideBlockIsNotCountedTwice() {
        let section = side(.warmup, format: .tabata, workSec: 20, restSec: 10, roundCount: 8, writtenDurationMin: 10, text: "Warm-up", movements: [airSquat])
        let plan = board([section, wod(format: .amrap, timeCapMin: 12)]).toTrainingSession()
        #expect(plan.plannedTotalMinutes == 22)
    }

    // MARK: - Order

    @Test(
        "A board that puts the block first or the routine first sets the order",
        arguments: [
            (ScannedSectionKind.warmup, true, SideBlockOrder.blockFirst),
            (.warmup, false, .notesFirst),
            (.cooldown, true, .blockFirst),
            (.cooldown, false, .notesFirst),
        ]
    )
    func writtenOrderIsMapped(kind: ScannedSectionKind, blockFirst: Bool, expected: SideBlockOrder) throws {
        let plan = board([wod(), side(kind, format: .tabata, workSec: 20, restSec: 10, roundCount: 8, text: "Text", movements: [airSquat], sideBlockFirst: blockFirst)]).toTrainingSession()
        let state = try #require(sideState(of: kind, in: plan))
        #expect(state.order == expected)
        #expect(state.resolvedOrder == expected)
    }

    @Test("A board silent about order keeps the plan default: warm-up notes first, cool-down block first")
    func silentOrderKeepsDefaults() throws {
        let plan = board([
            side(.warmup, format: .tabata, workSec: 20, restSec: 10, roundCount: 8, text: "Text", movements: [airSquat]),
            wod(),
            side(.cooldown, format: .tabata, workSec: 20, restSec: 10, roundCount: 8, text: "Text", movements: [airSquat]),
        ]).toTrainingSession()
        #expect(plan.warmUp?.order == nil)
        #expect(plan.warmUp?.resolvedOrder == .notesFirst)
        #expect(plan.coolDown?.order == nil)
        #expect(plan.coolDown?.resolvedOrder == .blockFirst)
    }

    @Test("The order is mapped even when the section has no block", arguments: [ScannedSectionKind.warmup, .cooldown])
    func orderWithoutABlock(kind: ScannedSectionKind) throws {
        let plan = board([wod(), side(kind, text: "Text only", sideBlockFirst: true)]).toTrainingSession()
        let state = try #require(sideState(of: kind, in: plan))
        #expect(state.block == nil)
        #expect(state.order == .blockFirst)
    }

    @Test("The warm-up and the cool-down keep their own orders")
    func ordersAreIndependent() {
        let plan = board([
            side(.warmup, text: "Warm", sideBlockFirst: true),
            wod(),
            side(.cooldown, text: "Cool", sideBlockFirst: false),
        ]).toTrainingSession()
        #expect(plan.warmUp?.order == .blockFirst)
        #expect(plan.coolDown?.order == .notesFirst)
    }

    @Test("normalized() hands the warm-up and cool-down back untouched, order included")
    func normalizedKeepsSideBlocks() {
        let sections = [
            side(.warmup, format: .tabata, workSec: 20, restSec: 10, roundCount: 8, text: "Warm", movements: [airSquat], sideBlockFirst: true),
            wod(),
            side(.cooldown, text: "Cool", sideBlockFirst: false),
        ]
        let result = board(sections).normalized()
        #expect(result.board.sections.first == sections.first)
        #expect(result.board.sections.last == sections.last)
        #expect(result.fixes.isEmpty)
    }

    @Test("The board's order survives encoding, a missing key reads as no order", arguments: [true, false])
    func sectionOrderRoundTrip(blockFirst: Bool) throws {
        let section = side(.warmup, text: "Text", sideBlockFirst: blockFirst)
        let data = try JSONEncoder().encode(section)
        #expect(try JSONDecoder().decode(ScannedSection.self, from: data).sideBlockFirst == blockFirst)

        var object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        object.removeValue(forKey: "sideBlockFirst")
        let stripped = try JSONSerialization.data(withJSONObject: object)
        #expect(try JSONDecoder().decode(ScannedSection.self, from: stripped).sideBlockFirst == nil)
    }

    @Test("A saved warm-up without an order reads back with the old layout")
    func savedPlanWithoutOrder() throws {
        let saved = WarmUpSession(goal: .timeLimit, time: 10, description: "Jog", order: .blockFirst)
        let data = try JSONEncoder().encode(saved)
        #expect(try JSONDecoder().decode(WarmUpSession.self, from: data) == saved)

        var object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        object.removeValue(forKey: "order")
        let legacy = try JSONDecoder().decode(WarmUpSession.self, from: JSONSerialization.data(withJSONObject: object))
        #expect(legacy.order == nil)
        #expect(legacy.resolvedOrder == .notesFirst)
    }

    // MARK: - Two warm-ups, two cool-downs

    @Test("The first warm-up and the first cool-down are the plan's")
    func firstSideSectionsWin() {
        let plan = board([
            side(.warmup, text: "Warm-up A"),
            side(.warmup, text: "Warm-up B"),
            wod(),
            side(.cooldown, text: "Cool-down A"),
            side(.cooldown, text: "Cool-down B"),
        ]).toTrainingSession()
        #expect(plan.warmUp?.description.contains("Warm-up A") == true)
        #expect(plan.coolDown?.description.contains("Cool-down A") == true)
    }

    @Test("A second warm-up or cool-down is not lost silently", arguments: [ScannedSectionKind.warmup, .cooldown])
    func secondSideSectionIsKept(kind: ScannedSectionKind) {
        let plan = board([side(kind, text: "Part A"), side(kind, text: "Part B"), wod()]).toTrainingSession()
        withKnownIssue("M-C1: only the first warm-up and cool-down reach the plan, the second section is dropped") {
            #expect(description(of: kind, in: plan)?.contains("Part A") == true)
            #expect(description(of: kind, in: plan)?.contains("Part B") == true)
        }
    }

    // MARK: - Review of side blocks

    @Test("Control: an unknown movement and a default cap in a workout block are flagged")
    func workoutBlocksAreReviewed() {
        let sections = [wod(format: .amrap, movements: [mystery])]
        let findings = reviewFindings(for: board(sections))
        #expect(hasUnknownMovement(findings))
        #expect(hasDefaultCap(findings))
    }

    @Test("An unknown movement and a default cap in a warm-up or cool-down block are flagged too", arguments: [ScannedSectionKind.warmup, .cooldown])
    func sideBlocksAreReviewed(kind: ScannedSectionKind) {
        let sections = [side(kind, format: .amrap, text: "Drill", movements: [mystery]), wod()]
        let findings = reviewFindings(for: board(sections))
        withKnownIssue("M-C2: the validator walks plan.workouts only, so an unknown movement in a side block is never flagged") {
            #expect(hasUnknownMovement(findings))
        }
        withKnownIssue("M-C2: the validator walks plan.workouts only, so a default cap on a side block is never flagged") {
            #expect(hasDefaultCap(findings))
        }
    }

    // MARK: - Helpers

    /// A movement the catalogue knows.
    private var airSquat: ScannedMovement {
        ScannedMovement(name: "air squat", targetValue: 20)
    }

    /// A movement name the catalogue does not know.
    private var mystery: ScannedMovement {
        ScannedMovement(name: "flux capacitor swings", rawName: "flux capacitor swings", targetValue: 10)
    }

    /// A mixed board around the given sections.
    private func board(_ sections: [ScannedSection]) -> ScannedBoard {
        ScannedBoard(boardKind: .mixed, title: "Board", activity: "crossTraining", sections: sections)
    }

    /// A strength block that raises no finding, so a test sees only what it put in.
    private func wod(
        format: ScannedSectionFormat = .none,
        timeCapMin: Double = 0,
        movements: [ScannedMovement]? = nil
    ) -> ScannedSection {
        let backSquat = ScannedMovement(name: "back squat", sets: [ScannedSet(value: 5, load: 80, loadUnit: .kg)])
        return ScannedSection(
            kind: format == .none ? .strength : .conditioning,
            name: "Main",
            format: format,
            timeCapMin: timeCapMin,
            movements: movements ?? [backSquat]
        )
    }

    /// A warm-up or cool-down section with only the fields these tests vary.
    private func side(
        _ kind: ScannedSectionKind,
        name: String = "",
        format: ScannedSectionFormat = .none,
        timeCapMin: Double = 0,
        workSec: Int = 0,
        restSec: Int = 0,
        roundCount: Int = 0,
        writtenDurationMin: Double = 0,
        text: String = "",
        movements: [ScannedMovement] = [],
        sideBlockFirst: Bool? = nil
    ) -> ScannedSection {
        ScannedSection(
            kind: kind,
            name: name,
            format: format,
            timeCapMin: timeCapMin,
            workSec: workSec,
            restSec: restSec,
            roundCount: roundCount,
            writtenDurationMin: writtenDurationMin,
            text: text,
            movements: movements,
            sideBlockFirst: sideBlockFirst
        )
    }

    /// The side block the plan holds for this kind, if any.
    private func sideBlock(of kind: ScannedSectionKind, in plan: TrainingSession) -> WorkoutSessionNew? {
        kind == .warmup ? plan.warmUp?.block : plan.coolDown?.block
    }

    /// The free-text description the plan holds for this side kind, if any.
    private func description(of kind: ScannedSectionKind, in plan: TrainingSession) -> String? {
        kind == .warmup ? plan.warmUp?.description : plan.coolDown?.description
    }

    /// The warm-up or cool-down as one value, so a test can run over both kinds.
    private func sideState(of kind: ScannedSectionKind, in plan: TrainingSession) -> (time: Int?, block: WorkoutSessionNew?, order: SideBlockOrder?, resolvedOrder: SideBlockOrder)? {
        if kind == .warmup {
            return plan.warmUp.map { (time: $0.time, block: $0.block, order: $0.order, resolvedOrder: $0.resolvedOrder) }
        }
        return plan.coolDown.map { (time: $0.time, block: $0.block, order: $0.order, resolvedOrder: $0.resolvedOrder) }
    }

    /// Every review finding the scan screen would list for the board, board-level and plan-level.
    private func reviewFindings(for board: ScannedBoard) -> [ScanFinding] {
        let result = board.normalized()
        let plan = result.board.toTrainingSession()
        return ScanReviewValidator.boardFindings(board: result.board, fixes: result.fixes, plan: plan)
            + ScanReviewValidator.planFindings(plan)
    }

    /// Whether any finding says a movement is unknown.
    private func hasUnknownMovement(_ findings: [ScanFinding]) -> Bool {
        findings.contains { finding in
            if case .unknownMovement = finding.kind { return true }
            return false
        }
    }

    /// Whether any finding says a default time cap was applied.
    private func hasDefaultCap(_ findings: [ScanFinding]) -> Bool {
        findings.contains { finding in
            if case .defaultTimeCapApplied = finding.kind { return true }
            return false
        }
    }
}
