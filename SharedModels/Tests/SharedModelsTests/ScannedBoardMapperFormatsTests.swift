//
//  ScannedBoardMapperFormatsTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba on 28/11/2026.
//

import Foundation
import Testing

@testable import SharedModels

/// Golden specification of how a scanned block's timing format becomes a plan block:
/// type, time cap, cadence, interval timer, ladders and the review findings around them.
///
/// Tests marked with `withKnownIssue` assert the behaviour we want; each one names the
/// finding of the scan diagnostics report it waits for and flips loudly once the code is fixed.
@Suite("Scanned board mapper: formats and time caps")
struct ScannedBoardMapperFormatsTests {

    // MARK: - For time

    @Test("For time keeps the cap written on the board")
    func forTimeKeepsWrittenCap() throws {
        let workout = try mapped(wod(.forTime, timeCapMin: 8))
        #expect(workout.type == .forTime)
        #expect(workout.timeCap == 8)
    }

    @Test("For time without a written cap has no cap, never a default")
    func forTimeWithoutCapHasNone() throws {
        let workout = try mapped(wod(.forTime))
        #expect(workout.type == .forTime)
        #expect(workout.timeCap == nil)
    }

    @Test("A ladder on a for-time block sets the rounds to the rung count and keeps the ladder")
    func forTimeLadderBecomesRounds() throws {
        let workout = try mapped(wod(.forTime, repScheme: [21, 15, 9]))
        #expect(workout.rounds == 3)
        #expect(workout.repScheme == [21, 15, 9])
        #expect(workout.openLadder == nil)
        #expect(workout.exercises.first?.plannedSets?.map(\.reps) == [21, 15, 9])
    }

    @Test("A written round count on a for-time block becomes the rounds")
    func forTimeRoundCount() throws {
        let workout = try mapped(wod(.forTime, roundCount: 3))
        #expect(workout.rounds == 3)
        #expect(workout.repScheme == nil)
    }

    @Test("The class budget is a note on the first block and never a block cap")
    func classBudgetIsOnlyANote() throws {
        let plan = board([wod(.forTime), wod(.amrap, timeCapMin: 10)], classTimeCapMin: 60).toTrainingSession()
        let first = try #require(plan.workouts.first)
        #expect(first.timeCap == nil)
        #expect(first.notes?.contains("Class budget 60 min") == true)
        #expect(plan.workouts.last?.notes == nil)
    }

    // MARK: - AMRAP and max effort

    @Test("AMRAP and max-effort blocks keep the written cap and have no round count", arguments: [ScannedSectionFormat.amrap, .maxEffort])
    func amrapKeepsWrittenCap(format: ScannedSectionFormat) throws {
        let workout = try mapped(wod(format, timeCapMin: 12, roundCount: 4))
        #expect(workout.type == .amrap)
        #expect(workout.timeCap == 12)
        #expect(workout.rounds == nil)
        #expect(workout.everySeconds == nil)
    }

    @Test("AMRAP and max-effort blocks without a written cap get the 15 minute default", arguments: [ScannedSectionFormat.amrap, .maxEffort])
    func amrapWithoutCapGetsDefault(format: ScannedSectionFormat) throws {
        let workout = try mapped(wod(format))
        #expect(workout.timeCap == 15)
    }

    @Test("Rounds not for time is plain strength work with the rounds and no clock")
    func roundsUntimedIsStrength() throws {
        let workout = try mapped(wod(.roundsUntimed, roundCount: 3))
        #expect(workout.type == .strength)
        #expect(workout.rounds == 3)
        #expect(workout.timeCap == nil)
    }

    @Test("Death By becomes a one-minute EMOM, because the plan has no type of its own for it")
    func deathByIsAMinuteEmom() throws {
        let workout = try mapped(wod(.deathBy))
        #expect(workout.type == .emom)
        #expect(workout.everySeconds == 60)
    }

    // MARK: - Tabata

    @Test("A standard 20/10 tabata of 8 rounds keeps the 4 minute cap and the rounds")
    func standardTabata() throws {
        let workout = try mapped(wod(.tabata, workSec: 20, restSec: 10, roundCount: 8))
        #expect(workout.type == .tabata)
        #expect(workout.rounds == 8)
        #expect(workout.timeCap == 4)
    }

    @Test("A tabata without a round count has no rounds and the 4 minute default cap")
    func tabataWithoutRounds() throws {
        let workout = try mapped(wod(.tabata, workSec: 20, restSec: 10))
        #expect(workout.rounds == nil)
        #expect(workout.timeCap == 4)
    }

    @Test("A written cap on a tabata wins over the computed one")
    func tabataWrittenCap() throws {
        let workout = try mapped(wod(.tabata, timeCapMin: 8, workSec: 40, restSec: 20, roundCount: 8))
        #expect(workout.timeCap == 8)
    }

    @Test(
        "A non-standard tabata caps at rounds x (work + rest)",
        arguments: [
            (40, 20, 8, 8),
            (30, 30, 6, 6),
            (30, 15, 8, 6),
        ]
    )
    func nonStandardTabataCap(work: Int, rest: Int, rounds: Int, expectedCap: Int) throws {
        let workout = try mapped(wod(.tabata, workSec: work, restSec: rest, roundCount: rounds))
        withKnownIssue("M-B1: a tabata always gets the 4 minute default cap, work and rest are ignored") {
            #expect(workout.timeCap == expectedCap)
        }
    }

    @Test("A tabata carries its work and rest into an interval timer", arguments: [(40, 20, 8), (20, 10, 8), (30, 30, 6)])
    func tabataKeepsWorkAndRest(work: Int, rest: Int, rounds: Int) throws {
        let workout = try mapped(wod(.tabata, workSec: work, restSec: rest, roundCount: rounds))
        withKnownIssue("M-B1: workSec and restSec of a tabata never reach the plan, no IntervalPlan is built") {
            #expect(workout.interval == IntervalPlan(workSeconds: work, restSeconds: rest, rounds: rounds))
        }
    }

    // MARK: - EMOM

    @Test("An EMOM with a written cap keeps the cap, the cadence and the round count")
    func emomWithWrittenCap() throws {
        let workout = try mapped(wod(.emom, timeCapMin: 10, everySec: 60, roundCount: 10))
        #expect(workout.type == .emom)
        #expect(workout.timeCap == 10)
        #expect(workout.everySeconds == 60)
        #expect(workout.rounds == 10)
    }

    @Test("A written cap beats rounds x cadence")
    func emomWrittenCapWins() throws {
        let workout = try mapped(wod(.emom, timeCapMin: 10, everySec: 60, roundCount: 8))
        #expect(workout.timeCap == 10)
    }

    @Test("An E2MOM keeps its two minute cadence")
    func emomTwoMinuteCadence() throws {
        let workout = try mapped(wod(.emom, timeCapMin: 12, everySec: 120, roundCount: 6))
        #expect(workout.everySeconds == 120)
        #expect(workout.rounds == 6)
    }

    @Test("An EMOM with no written cap keeps the 12 minute default while no round count is known")
    func emomWithoutCapOrRoundsGetsDefault() throws {
        let workout = try mapped(wod(.emom, everySec: 60))
        #expect(workout.timeCap == 12)
    }

    @Test(
        "An EMOM without a written cap runs rounds x cadence, rounded up to a whole minute",
        arguments: [
            (60, 10, 10),
            (90, 10, 15),
            (45, 8, 6),
            (30, 20, 10),
            (90, 5, 8),
        ]
    )
    func emomCapFromRoundsAndCadence(everySec: Int, rounds: Int, expectedCap: Int) throws {
        let workout = try mapped(wod(.emom, everySec: everySec, roundCount: rounds))
        withKnownIssue("M-B2: an EMOM without a written cap gets the fixed 12 minute default, not roundCount x everySec") {
            #expect(workout.timeCap == expectedCap)
        }
    }

    @Test("An EMOM cadence of 0 is read as one minute")
    func emomZeroCadenceIsAMinute() throws {
        let workout = try mapped(wod(.emom, timeCapMin: 10, everySec: 0, roundCount: 10))
        #expect(workout.everySeconds == 60)
    }

    @Test("A missing EMOM cadence is something the athlete must be told about")
    func emomZeroCadenceIsFlagged() {
        let findings = reviewFindings(for: board([wod(.emom, timeCapMin: 10, everySec: 0, roundCount: 10)]))
        withKnownIssue("M-B3: an EMOM with everySec 0 silently becomes 60 s, no finding is raised") {
            #expect(!findings.isEmpty)
        }
    }

    @Test("Other formats carry no cadence", arguments: [ScannedSectionFormat.forTime, .amrap, .tabata, .intervals, .roundsUntimed])
    func onlyEmomsHaveACadence(format: ScannedSectionFormat) throws {
        let workout = try mapped(wod(format, timeCapMin: 10, everySec: 90, workSec: 30, restSec: 30, roundCount: 4))
        #expect(workout.everySeconds == nil)
    }

    // MARK: - Intervals

    @Test("Intervals map to an interval timer with the work, rest and rounds written")
    func intervalsBuildATimer() throws {
        let workout = try mapped(wod(.intervals, workSec: 180, restSec: 60, roundCount: 8))
        #expect(workout.type == .intervals)
        #expect(workout.interval == IntervalPlan(workSeconds: 180, restSeconds: 60, rounds: 8))
        #expect(workout.rounds == nil)
    }

    @Test("Intervals with a rest of zero keep a rest of zero")
    func intervalsWithoutRest() throws {
        let workout = try mapped(wod(.intervals, workSec: 60, roundCount: 5))
        #expect(workout.interval == IntervalPlan(workSeconds: 60, restSeconds: 0, rounds: 5))
    }

    @Test("Intervals without a work time cannot build a timer")
    func intervalsWithoutWorkSeconds() throws {
        let workout = try mapped(wod(.intervals, restSec: 60, roundCount: 5))
        #expect(workout.type == .intervals)
        #expect(workout.interval == nil)
    }

    @Test("Intervals without a work time or a round count are something the athlete must be told about", arguments: [
        (0, 60, 5),
        (180, 60, 0),
    ])
    func incompleteIntervalsAreFlagged(work: Int, rest: Int, rounds: Int) {
        let findings = reviewFindings(for: board([wod(.intervals, workSec: work, restSec: rest, roundCount: rounds)]))
        withKnownIssue("M-B4: intervals missing workSec lose the whole timer, missing roundCount silently means one round") {
            #expect(!findings.isEmpty)
        }
    }

    @Test("Intervals add up to rounds x (work + rest) in the planned total", arguments: [
        (180, 60, 8, 32),
        (180, 60, 5, 20),
        (30, 30, 12, 12),
    ])
    func intervalsCountInTheTotal(work: Int, rest: Int, rounds: Int, expectedMinutes: Int) {
        let plan = board([wod(.intervals, workSec: work, restSec: rest, roundCount: rounds)]).toTrainingSession()
        withKnownIssue("M-B5: plannedTotalMinutes sums timeCap only, an interval block counts as 0 minutes") {
            #expect(plan.plannedTotalMinutes == expectedMinutes)
        }
    }

    // MARK: - Block type by kind and format

    @Test("A mobility block stays mobility whatever format the reader saw", arguments: ScannedSectionFormat.allCases)
    func mobilityKindWins(format: ScannedSectionFormat) throws {
        let workout = try mapped(wod(format, kind: .mobility, roundCount: 2))
        #expect(workout.type == .mobility)
        #expect(workout.timeCap == nil)
    }

    @Test("Set work without a format is strength", arguments: [ScannedSectionKind.strength, .accessory, .skill])
    func setWorkIsStrength(kind: ScannedSectionKind) throws {
        let workout = try mapped(wod(.none, kind: kind, movements: [squat(sets: [.init(value: 5, load: 80, loadUnit: .kg)])]))
        #expect(workout.type == .strength)
        #expect(workout.timeCap == nil)
        #expect(workout.rounds == nil)
    }

    @Test("Set work led by an Olympic lift is Olympic weightlifting")
    func olympicLiftSetWork() throws {
        let snatch = ScannedMovement(name: "snatch", sets: [.init(value: 2, load: 70, loadUnit: .percentOfMax)])
        let workout = try mapped(wod(.none, kind: .strength, movements: [snatch]))
        #expect(workout.type == .olympicWeightlifting)
    }

    @Test("A conditioning block with a written set table in reps or seconds is set work, not an AMRAP", arguments: [SetUnit.reps, .seconds])
    func conditioningSetTableIsStrength(unit: SetUnit) throws {
        let workout = try mapped(wod(.none, kind: .conditioning, movements: [squat(sets: [.init(value: 30, unit: unit)])]))
        #expect(workout.type == .strength)
        #expect(workout.timeCap == nil)
    }

    @Test("A conditioning block with no format and no set table falls back to an AMRAP with the default cap")
    func conditioningWithoutFormatIsAnAmrap() throws {
        let workout = try mapped(wod(.none, kind: .conditioning))
        #expect(workout.type == .amrap)
        #expect(workout.timeCap == 15)
    }

    @Test("A distance or calorie set table is set work, not an AMRAP with a 15 minute cap", arguments: [SetUnit.meters, .calories])
    func conditioningDistanceSetTableIsNotAnAmrap(unit: SetUnit) throws {
        let sets = Array(repeating: ScannedSet(value: unit == .meters ? 500 : 15, unit: unit), count: 4)
        let workout = try mapped(wod(.none, kind: .conditioning, movements: [rower(sets: sets)]))
        #expect(workout.type != .amrap)
        #expect(workout.timeCap == nil)
    }

    @Test("A run before every station becomes a fitness-run plan, and only when there are stations")
    func runBeforeEachStation() throws {
        let withStations = try mapped(wod(.forTime, runBeforeEachMeters: 200))
        #expect(withStations.fitnessRun == FitnessRunPlan(runMeters: 200))
        let empty = try #require(board([wod(.forTime, runBeforeEachMeters: 200, movements: [])]).toTrainingSession().workouts.first)
        #expect(empty.fitnessRun == nil)
    }

    // MARK: - Written minutes

    @Test(
        "A written cap in fractional minutes is rounded up, never down, so the plan never cuts the athlete short",
        arguments: [
            (12.0, 12),
            (12.5, 13),
            (7.5, 8),
            (0.5, 1),
            (20.0, 20),
        ]
    )
    func capRoundsUpToWholeMinutes(written: Double, expected: Int) throws {
        // The plan stores whole minutes (`timeCap: Int?`), so the choice is up or down; up keeps the total honest.
        let workout = try mapped(wod(.amrap, timeCapMin: written))
        #expect(workout.timeCap == expected)
    }

    @Test("The class budget rounds up like a cap")
    func classBudgetRoundsUp() throws {
        let plan = board([wod(.forTime)], classTimeCapMin: 60.5).toTrainingSession()
        #expect(plan.workouts.first?.notes?.contains("Class budget 61 min") == true)
    }

    @Test("The planned total adds the warm-up, every block cap and the cool-down")
    func plannedTotalAddsEverything() {
        let sections = [
            ScannedSection(kind: .warmup, writtenDurationMin: 10, text: "Easy jog"),
            wod(.amrap, timeCapMin: 12),
            wod(.forTime, timeCapMin: 8),
            wod(.forTime),
            ScannedSection(kind: .cooldown, writtenDurationMin: 5, text: "Stretch"),
        ]
        #expect(board(sections).toTrainingSession().plannedTotalMinutes == 35)
    }

    @Test("A block that gets the default cap counts the default in the planned total")
    func plannedTotalCountsDefaults() {
        #expect(board([wod(.amrap)]).toTrainingSession().plannedTotalMinutes == 15)
    }

    // MARK: - Ladders

    @Test("An open ladder steps by the gap between its first two written rungs", arguments: [
        ([1, 2, 3], 1, 1),
        ([2, 4, 6], 2, 2),
        ([5, 4, 3], 5, -1),
        ([3], 3, 1),
    ])
    func openLadderGuessesTheStep(written: [Int], firstRung: Int, step: Int) throws {
        let workout = try mapped(wod(.amrap, timeCapMin: 10, repScheme: written, repSchemeContinues: true))
        #expect(workout.openLadder == OpenLadderPlan(firstRung: firstRung, step: step))
        #expect(workout.repScheme == nil)
        #expect(workout.exercises.first?.plannedSets == nil)
        #expect(workout.rounds == nil)
    }

    @Test("An open ladder never goes below zero reps")
    func openLadderStopsAtZero() throws {
        let workout = try mapped(wod(.amrap, timeCapMin: 10, repScheme: [3, 2, 1], repSchemeContinues: true))
        let ladder = try #require(workout.openLadder)
        #expect(ladder.rungs(count: 5) == [3, 2, 1, 0, 0])
    }

    @Test("A closed ladder never becomes an open one")
    func closedLadderStaysClosed() throws {
        let workout = try mapped(wod(.forTime, repScheme: [21, 15, 9], repSchemeContinues: false))
        #expect(workout.openLadder == nil)
        #expect(workout.repScheme == [21, 15, 9])
    }

    @Test("An open ladder whose rungs do not climb evenly is guessed from the first two, and says so")
    func irregularOpenLadderIsFlagged() throws {
        let section = wod(.amrap, timeCapMin: 10, repScheme: [1, 2, 3, 5], repSchemeContinues: true)
        let workout = try mapped(section)
        #expect(workout.openLadder == OpenLadderPlan(firstRung: 1, step: 1))
        let findings = reviewFindings(for: board([section]))
        withKnownIssue("M-B8: a guessed ladder step never raises a finding") {
            #expect(!findings.isEmpty)
        }
    }

    // MARK: - normalized()

    @Test("A ladder together with a round count drops the round count and reports it", arguments: [ScannedSectionFormat.forTime, .amrap])
    func ladderWinsOverRoundCount(format: ScannedSectionFormat) {
        let result = board([wod(format, roundCount: 3, repScheme: [21, 15, 9])]).normalized()
        #expect(result.board.sections.first?.roundCount == 0)
        #expect(result.board.sections.first?.repScheme == [21, 15, 9])
        #expect(result.fixes.map { $0.kind } == [.ladderAndRoundsBothSet])
        #expect(result.fixes.map { $0.sectionIndex } == [0])
    }

    @Test("An EMOM with a ladder keeps its round count, because the count is how long the clock runs")
    func emomLadderKeepsRoundCount() {
        let result = board([wod(.emom, everySec: 60, roundCount: 10, repScheme: [3, 5, 7])]).normalized()
        withKnownIssue("M-B6: normalized() zeroes roundCount whenever a ladder is present, whatever the format") {
            #expect(result.board.sections.first?.roundCount == 10)
            #expect(result.fixes.isEmpty)
        }
    }

    @Test("A block without a ladder keeps its round count untouched", arguments: [ScannedSectionFormat.emom, .forTime, .roundsUntimed, .tabata])
    func roundCountWithoutLadderIsKept(format: ScannedSectionFormat) {
        let result = board([wod(format, everySec: 60, roundCount: 6)]).normalized()
        #expect(result.board.sections.first?.roundCount == 6)
        #expect(result.fixes.isEmpty)
    }

    @Test("Fix indexes count workout blocks only, so a warm-up in front does not shift them")
    func fixIndexSkipsSideBlocks() {
        let sections = [
            ScannedSection(kind: .warmup, text: "Jog", sideBlockFirst: true),
            wod(.amrap, timeCapMin: 5, roundCount: 2, repScheme: [1, 2, 3]),
            wod(.forTime, roundCount: 3, repScheme: [21, 15, 9]),
        ]
        let result = board(sections).normalized()
        #expect(result.fixes.filter { $0.kind == .ladderAndRoundsBothSet }.map { $0.sectionIndex } == [0, 1])
        #expect(result.board.sections.first?.sideBlockFirst == true)
    }

    // MARK: - Helpers

    /// A board around the given sections with an optional class budget.
    private func board(_ sections: [ScannedSection], classTimeCapMin: Double = 0) -> ScannedBoard {
        ScannedBoard(boardKind: .wodDay, title: "Board", activity: "crossTraining", classTimeCapMin: classTimeCapMin, sections: sections)
    }

    /// A conditioning section with only the fields these tests vary.
    private func wod(
        _ format: ScannedSectionFormat,
        kind: ScannedSectionKind = .conditioning,
        timeCapMin: Double = 0,
        everySec: Int = 0,
        workSec: Int = 0,
        restSec: Int = 0,
        roundCount: Int = 0,
        repScheme: [Int] = [],
        repSchemeContinues: Bool = false,
        runBeforeEachMeters: Int = 0,
        movements: [ScannedMovement] = [ScannedMovement(name: "thruster", targetValue: 10)]
    ) -> ScannedSection {
        ScannedSection(
            kind: kind,
            name: "WOD",
            format: format,
            timeCapMin: timeCapMin,
            everySec: everySec,
            workSec: workSec,
            restSec: restSec,
            roundCount: roundCount,
            repScheme: repScheme,
            repSchemeContinues: repSchemeContinues,
            runBeforeEachMeters: runBeforeEachMeters,
            movements: movements
        )
    }

    /// A back squat movement with the given written sets.
    private func squat(sets: [ScannedSet]) -> ScannedMovement {
        ScannedMovement(name: "back squat", sets: sets)
    }

    /// A rowing movement with the given written sets.
    private func rower(sets: [ScannedSet]) -> ScannedMovement {
        ScannedMovement(name: "row", sets: sets)
    }

    /// The first workout block the mapper builds from this section.
    private func mapped(_ section: ScannedSection) throws -> WorkoutSessionNew {
        try #require(board([section]).toTrainingSession().workouts.first)
    }

    /// Every review finding the scan screen would list for the board, board-level and plan-level.
    private func reviewFindings(for board: ScannedBoard) -> [ScanFinding] {
        let result = board.normalized()
        let plan = result.board.toTrainingSession()
        return ScanReviewValidator.boardFindings(board: result.board, fixes: result.fixes, plan: plan)
            + ScanReviewValidator.planFindings(plan)
    }
}
