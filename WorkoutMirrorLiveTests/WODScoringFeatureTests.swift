//
//  WODScoringFeatureTests.swift
//  WorkoutMirrorLiveTests
//
//  Created by Sebastian Ściuba on 08/11/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels
import Testing

@testable import WorkoutMirrorLive

/// Pins the two rules a result card cannot express in its types: which status the
/// header carries, and what "Done" turns each kind of entry into. Both are matrices
/// an edit can shift silently, because every branch keeps compiling either way.
///
/// Each test name starts with the scenario it pins (`PLANS/wyniki-treningu-scenariusze.md`). A failing
/// test means a decision changed: discuss it and decide consciously, then update plan and test together.
@MainActor
struct WODScoringFeatureTests {

    // MARK: - Fixtures

    private static func state(
        wodType: ExerciseWorkoutType,
        scoreResult: WodScoreResult = .completed,
        exercises: [ExerciseLogInput] = [],
        capMinutes: Int? = nil,
        isReadOnly: Bool = false,
        wasScored: Bool = false
    ) -> WODScoringFeature.State {
        WODScoringFeature.State(
            wodIndex: 0,
            result: WorkoutSessionResult(
                name: "WOD 1",
                description: "",
                scoreResult: scoreResult,
                exercises: exercises
            ),
            wodType: wodType,
            capMinutes: capMinutes,
            isReadOnly: isReadOnly,
            wasScored: wasScored
        )
    }

    // MARK: - Status

    /// The invariant that no type can enforce: `wodStatus` and `isDNF` are two
    /// sources of truth about the same fact, so a card could claim a WOD was
    /// completed while its own score says the cap cut it short.
    @Test("S12, S13 · A card that did not finish never shows the completed pill")
    func s12_s13_unfinishedNeverReadsAsCompleted() {
        let card = Self.state(
            wodType: .forTime,
            scoreResult: .amrap(rounds: 3, extraReps: 49),
            capMinutes: 12,
            isReadOnly: true,
            wasScored: true
        )

        #expect(card.isDNF)
        #expect(card.statusKind != .pill(.completed))
        #expect(card.statusKind == .pill(.notFinished))
    }

    @Test("S11 · A capped For Time offers the choice while it is still editable")
    func s11_cappedForTimeOffersTheSegment() {
        let card = Self.state(wodType: .forTime, capMinutes: 12)
        #expect(card.statusKind == .segment(.completed))
    }

    @Test("S1, S5, S17, S20 · Formats that carry no verdict show no control at all")
    func s1_s5_s17_s20_formatsWithoutAVerdict() {
        for wodType in [ExerciseWorkoutType.strength, .olympicWeightlifting, .amrap, .intervals] {
            #expect(Self.state(wodType: wodType, wasScored: true).statusKind == nil, "\(wodType)")
        }
    }

    @Test("S7 · An untouched card shows no verdict until something is entered")
    func s7_emptyCardShowsNoVerdict() {
        #expect(Self.state(wodType: .emom).statusKind == nil)
        #expect(Self.state(wodType: .emom, wasScored: true).statusKind == .pill(.completed))
    }

    // MARK: - Done

    @Test("S1 · Lifting scores the heaviest load across the block")
    func s1_liftingScoresTheHeaviestLoad() async {
        let store = TestStore(
            initialState: Self.state(
                wodType: .strength,
                exercises: [
                    ExerciseLogInput(sets: [SetEntry(reps: 5, weight: 100), SetEntry(reps: 3, weight: 120)])
                ]
            )
        ) {
            WODScoringFeature()
        }

        await store.send(.view(.doneTapped)) {
            $0.result.scoreResult = .forLoad(weight: 120)
            $0.phase = .entered
        }
    }

    /// A block of bodyweight sets has no load, yet the reps typed are a result to keep.
    @Test("S4, S6 · Bodyweight sets finish as entered, with no load to score")
    func s4_s6_bodyweightSetsFinishWithoutALoad() async {
        let store = TestStore(
            initialState: Self.state(
                wodType: .strength,
                exercises: [
                    ExerciseLogInput(
                        exerciseType: .handstandPushUps,
                        sets: (0..<5).map { _ in SetEntry(reps: 5) }
                    )
                ]
            )
        ) {
            WODScoringFeature()
        }

        await store.send(.view(.doneTapped)) {
            $0.phase = .entered
        }
    }

    /// A block whose only entry is a "max" total is still a result, not an empty card.
    @Test("S2 · A lone max total finishes the card as entered")
    func s2_loneMaxTotalFinishesAsEntered() async {
        let store = TestStore(
            initialState: Self.state(
                wodType: .strength,
                exercises: [
                    ExerciseLogInput(exerciseType: .handstandPushUps, maxEffortUnit: .reps, actualReps: "12")
                ]
            )
        ) {
            WODScoringFeature()
        }

        await store.send(.view(.doneTapped)) {
            $0.phase = .entered
        }
    }

    /// Strict Press: five HSPU sets and five loaded sets in one block, scored by the bar.
    @Test("S2 · A strength block with bodyweight and loaded lifts scores the loaded one")
    func s2_mixedStrengthBlockScoresTheLoadedLift() async {
        let store = TestStore(
            initialState: Self.state(
                wodType: .strength,
                exercises: [
                    ExerciseLogInput(
                        exerciseType: .handstandPushUps,
                        sets: (0..<5).map { _ in SetEntry(reps: 5) }
                    ),
                    ExerciseLogInput(
                        exerciseType: .shoulderPress,
                        sets: (0..<5).map { _ in SetEntry(reps: 5, weight: 30) }
                    ),
                ]
            )
        ) {
            WODScoringFeature()
        }

        await store.send(.view(.doneTapped)) {
            $0.result.scoreResult = .forLoad(weight: 30)
            $0.phase = .entered
        }
    }

    @Test("S11 · A timed block scores the clock")
    func s11_timedBlockScoresTheClock() async {
        var initial = Self.state(wodType: .forTime, capMinutes: 12)
        initial.draftMinutes = 9
        initial.draftSeconds = 30

        let store = TestStore(initialState: initial) { WODScoringFeature() }

        await store.send(.view(.doneTapped)) {
            $0.result.scoreResult = .forTime(time: 570)
            $0.phase = .entered
        }
    }

    @Test("S17 · An AMRAP scores rounds plus loose reps")
    func s17_amrapScoresRoundsAndReps() async {
        var initial = Self.state(wodType: .amrap, capMinutes: 20)
        initial.dnfRounds = 5
        initial.dnfExtraReps = 3

        let store = TestStore(initialState: initial) { WODScoringFeature() }

        await store.send(.view(.doneTapped)) {
            $0.result.scoreResult = .amrap(rounds: 5, extraReps: 3)
            $0.phase = .entered
        }
    }

    /// The headline is the sum of the per-movement fields, whatever unit each
    /// field was stored in — the team board ranks both formats by total reps.
    @Test("S7, S9 · EMOM and Tabata score the sum of the movement totals")
    func s7_s9_totalPerMovementSumsTheFields() async {
        let store = TestStore(
            initialState: Self.state(
                wodType: .emom,
                exercises: [
                    ExerciseLogInput(target: .reps(10), actualReps: "54x"),
                    ExerciseLogInput(target: .calories(20), actualReps: "20 cal"),
                ]
            )
        ) {
            WODScoringFeature()
        }

        await store.send(.view(.doneTapped)) {
            $0.result.scoreResult = .forReps(reps: 74)
            $0.phase = .entered
        }
    }

    @Test("S19, S20 · Mobility carries no load and no clock — done means done")
    func s19_s20_confirmationJustCompletes() async {
        let store = TestStore(initialState: Self.state(wodType: .mobility)) {
            WODScoringFeature()
        }

        await store.send(.view(.doneTapped)) {
            $0.phase = .entered
        }
    }

    // MARK: - Read-only

    /// The gate lives at the entrance of the reducer rather than in each case, so
    /// this pins that a card built read-only ignores everything the view could send.
    @Test("All scenarios · A read-only card ignores every action the view can send")
    func all_readOnlyCardIgnoresEverything() async {
        let store = TestStore(
            initialState: Self.state(wodType: .forTime, capMinutes: 12, isReadOnly: true, wasScored: true)
        ) {
            WODScoringFeature()
        }

        await store.send(.view(.startEditingTapped))
        await store.send(.view(.setStatus(.notFinished)))
        await store.send(.view(.addNoteTapped))
        await store.send(.view(.updateRounds(4)))
    }

    // MARK: - Fitness run

    /// Three stations behind a 1000 m run, built the way the results builder writes them:
    /// the whole run first, then one row per station.
    private static func fitnessRunState() -> WODScoringFeature.State {
        let run = ExerciseTarget.meters(3000)
        let ski = ExerciseTarget.meters(1000)
        let sled = ExerciseTarget.meters(50)
        let wallBalls = ExerciseTarget.reps(100)
        return WODScoringFeature.State(
            wodIndex: 0,
            result: WorkoutSessionResult(
                name: "WOD 1",
                description: "",
                exercises: [
                    ExerciseLogInput(
                        exerciseType: .running, target: run,
                        plannedReps: run.compactString, actualReps: run.compactString
                    ),
                    ExerciseLogInput(
                        exerciseType: .skiErg, target: ski,
                        plannedReps: ski.compactString, actualReps: ski.compactString
                    ),
                    ExerciseLogInput(
                        exerciseType: .sledPush, target: sled,
                        plannedReps: sled.compactString, plannedWeight: 152,
                        actualWeight: 152, actualReps: sled.compactString
                    ),
                    ExerciseLogInput(
                        exerciseType: .wallBalls, target: wallBalls,
                        plannedReps: wallBalls.compactString, plannedWeight: 6,
                        actualWeight: 6, actualReps: wallBalls.compactString
                    ),
                ]
            ),
            wodType: .forTime,
            fitnessRun: FitnessRunPlan(runMeters: 1000)
        )
    }

    private static func fitnessRunStore() -> TestStoreOf<WODScoringFeature> {
        let store = TestStore(initialState: fitnessRunState()) { WODScoringFeature() }
        store.exhaustivity = .off
        return store
    }

    @Test("S15 · A fitness run offers the choice even without a cap")
    func s15_fitnessRunOffersTheSegmentWithoutACap() {
        #expect(Self.fitnessRunState().statusKind == .segment(.completed))
        #expect(Self.state(wodType: .forTime).statusKind == nil)
    }

    @Test("S15 · A fitness run counts its stations and never offers all of them as unfinished")
    func s15_fitnessRunCountsStations() async {
        let store = Self.fitnessRunStore()
        #expect(store.state.runRowIndex == 0)
        #expect(store.state.stationCount == 3)

        await store.send(.view(.setStatus(.notFinished)))
        await store.send(.view(.updateRounds(99)))
        #expect(store.state.dnfRounds == 2)
    }

    /// Counting from zero would empty every row on the flip, typed values included.
    @Test("S15 · The flip to unfinished starts one station short and keeps what was typed")
    func s15_flipStartsOneStationShort() async {
        let store = Self.fitnessRunStore()

        await store.send(.view(.updateExerciseWeight(exerciseIndex: 2, text: "130")))
        await store.send(.view(.setStatus(.notFinished)))

        let rows = store.state.result.exercises
        #expect(store.state.dnfRounds == 2)
        #expect(store.state.interruptedExerciseIndex == 3)
        #expect(rows[2].actualWeight == 130)
        #expect(rows[3].actualReps == nil)
        #expect(rows[0].actualReps == ExerciseTarget.meters(2000).compactString)
    }

    @Test("S15 · Stopping short empties the stations never reached and counts the runs done")
    func s15_unfinishedFitnessRunRedrawsTheList() async {
        let store = Self.fitnessRunStore()

        await store.send(.view(.setStatus(.notFinished)))
        await store.send(.view(.updateRounds(1)))

        let rows = store.state.result.exercises
        #expect(store.state.interruptedExerciseIndex == 2)
        #expect(rows[0].actualReps == ExerciseTarget.meters(1000).compactString)
        #expect(rows[1].actualReps == rows[1].plannedReps)
        #expect(rows[2].actualReps == nil)
        #expect(rows[2].actualWeight == nil)
        #expect(rows[3].actualReps == nil)
    }

    @Test("S15 · Work on the interrupted station is stored in its own unit and earns its run")
    func s15_partialStationKeepsItsUnit() async {
        let store = Self.fitnessRunStore()

        await store.send(.view(.setStatus(.notFinished)))
        await store.send(.view(.updateRounds(1)))
        await store.send(.view(.updateExtraReps(20)))

        let rows = store.state.result.exercises
        #expect(rows[2].actualReps == ExerciseTarget.meters(20).compactString)
        #expect(rows[2].actualWeight == 152)
        #expect(rows[0].actualReps == ExerciseTarget.meters(2000).compactString)
        #expect(rows[3].actualReps == nil)
    }

    @Test("S15 · Moving the counter takes the partial work with the station it belonged to")
    func s15_movingTheCounterDropsThePartial() async {
        let store = Self.fitnessRunStore()

        await store.send(.view(.setStatus(.notFinished)))
        await store.send(.view(.updateRounds(1)))
        await store.send(.view(.updateExtraReps(20)))
        await store.send(.view(.updateRounds(2)))

        let rows = store.state.result.exercises
        #expect(store.state.dnfExtraReps == 0)
        #expect(rows[2].actualReps == rows[2].plannedReps)
        #expect(rows[2].actualWeight == 152)
        #expect(store.state.interruptedExerciseIndex == 3)
        #expect(rows[3].actualReps == nil)
        #expect(rows[0].actualReps == ExerciseTarget.meters(2000).compactString)
    }

    @Test("S15 · Back to completed restores the plan and keeps what the athlete typed")
    func s15_completedRestoresTheList() async {
        let store = Self.fitnessRunStore()

        await store.send(.view(.updateExerciseWeight(exerciseIndex: 2, text: "130")))
        await store.send(.view(.setStatus(.notFinished)))
        await store.send(.view(.updateRounds(2)))
        await store.send(.view(.setStatus(.completed)))

        let rows = store.state.result.exercises
        #expect(store.state.interruptedExerciseIndex == nil)
        #expect(rows[0].actualReps == ExerciseTarget.meters(3000).compactString)
        #expect(rows[2].actualWeight == 130)
        #expect(rows[3].actualReps == rows[3].plannedReps)
        #expect(rows[3].actualWeight == 6)
    }

    @Test("S15 · An unfinished fitness run scores stations plus the partial work")
    func s15_unfinishedFitnessRunScore() async {
        let store = Self.fitnessRunStore()

        await store.send(.view(.setStatus(.notFinished)))
        await store.send(.view(.updateRounds(1)))
        await store.send(.view(.updateExtraReps(20)))
        await store.send(.view(.doneTapped))

        #expect(store.state.result.scoreResult == .amrap(rounds: 1, extraReps: 20))
        #expect(store.state.isDNF)
        #expect(store.state.phase == .entered)
    }

    /// The stations are done once each; the flat-round arithmetic of a capped For Time
    /// would multiply their targets by the counter.
    @Test("S15 · A fitness run never multiplies a station by the counter")
    func s15_fitnessRunDoesNotMultiplyStations() async {
        let store = Self.fitnessRunStore()

        await store.send(.view(.setStatus(.notFinished)))
        await store.send(.view(.updateRounds(2)))

        #expect(!store.state.roundDrivesReps)
        #expect(store.state.result.exercises[1].actualReps == ExerciseTarget.meters(1000).compactString)
    }

    // MARK: - Open ladder

    /// "AMRAP 15': 1-2-3-4-5-6-…" over three movements, none with a number of its own.
    private static func openLadderStore() -> TestStoreOf<WODScoringFeature> {
        let state = WODScoringFeature.State(
            wodIndex: 0,
            result: WorkoutSessionResult(
                name: "WOD 2",
                description: "",
                exercises: [
                    ExerciseLogInput(exerciseType: .toesToBar),
                    ExerciseLogInput(exerciseType: .burpeeBoxJumps),
                    ExerciseLogInput(exerciseType: .deadlift, plannedWeight: 80, actualWeight: 80),
                ]
            ),
            wodType: .amrap,
            capMinutes: 15,
            openLadder: OpenLadderPlan(firstRung: 1, step: 1)
        )
        let store = TestStore(initialState: state) { WODScoringFeature() }
        store.exhaustivity = .off
        return store
    }

    @Test("S16 · An open ladder writes every movement's reps from the two counters")
    func s16_openLadderCountsFromTheCounters() async {
        let store = Self.openLadderStore()

        await store.send(.view(.updateRounds(8)))
        await store.send(.view(.updateExtraReps(15)))

        let rows = store.state.result.exercises
        #expect(rows.map(\.actualReps) == ["45", "42", "36"])
        #expect(rows[2].actualWeight == 80)
        #expect(store.state.derivedRepsIndices == [0, 1, 2])
        #expect(store.state.openLadderShares[0] == .init(whole: 36, partial: 9))
        #expect(store.state.openLadderShares[1] == .init(whole: 36, partial: 6))
        #expect(store.state.openLadderShares[2] == .init(whole: 36, partial: 0))
    }

    @Test("S16 · Loose reps stop one short of a whole round")
    func s16_openLadderCapsLooseReps() async {
        let store = Self.openLadderStore()

        await store.send(.view(.updateRounds(8)))
        await store.send(.view(.updateExtraReps(99)))
        #expect(store.state.dnfExtraReps == 26)

        // Round 3 holds three reps of each of the three movements.
        await store.send(.view(.updateRounds(2)))
        #expect(store.state.dnfExtraReps == 8)
        #expect(store.state.result.exercises.map(\.actualReps) == ["6", "6", "5"])
    }

    @Test("S16 · An open ladder scores rounds plus loose reps like any AMRAP")
    func s16_openLadderScore() async {
        let store = Self.openLadderStore()

        await store.send(.view(.updateRounds(8)))
        await store.send(.view(.updateExtraReps(15)))
        await store.send(.view(.doneTapped))

        #expect(store.state.result.scoreResult == .amrap(rounds: 8, extraReps: 15))
        #expect(!store.state.isDNF)
    }

    @Test("S16 · A ladder that climbs by two counts its own rungs")
    func s16_openLadderWithAStep() {
        let ladder = OpenLadderPlan(writtenRungs: [2, 4, 6])
        #expect(ladder == OpenLadderPlan(firstRung: 2, step: 2))
        #expect(ladder?.rungs(count: 4) == [2, 4, 6, 8])
        #expect(ladder?.summary == "2-4-6-8-10-12…")
        #expect(OpenLadderPlan(writtenRungs: []) == nil)
    }

    @Test("S12 · A lone movement counts its own reps and shows no rounds tile")
    func s12_loneMovementHasNoRoundsTile() {
        var state = Self.state(
            wodType: .forTime,
            exercises: [ExerciseLogInput(exerciseType: .burpees, category: .mixed, target: .reps(100), plannedReps: "100")],
            capMinutes: 10
        )
        state.wodStatus = .notFinished
        state.dnfExtraReps = 72

        let counters = state.counters
        #expect(!counters.showsRounds)
        #expect(counters.reps == 72)
        #expect(counters.repsTotal == 100)
        #expect(counters.movementName == state.result.exercises[0].displayName)
    }

    @Test("S13 · Several movements keep the rounds tile")
    func s13_severalMovementsKeepTheRoundsTile() {
        var state = Self.state(
            wodType: .forTime,
            exercises: [
                ExerciseLogInput(exerciseType: .burpees, category: .mixed, target: .reps(20), plannedReps: "20"),
                ExerciseLogInput(exerciseType: .pullUps, category: .gymnastics, target: .reps(10), plannedReps: "10"),
            ],
            capMinutes: 10
        )
        state.wodStatus = .notFinished

        #expect(state.counters.showsRounds)
    }

    @Test("S12 · Back to Completed restores the planned reps an unfinished attempt had lowered")
    func s12_completedRestoresPlannedReps() async {
        var initial = Self.state(
            wodType: .forTime,
            exercises: [ExerciseLogInput(exerciseType: .burpees, category: .mixed, target: .reps(100), plannedReps: "100", actualReps: "72")],
            capMinutes: 10
        )
        initial.wodStatus = .notFinished
        initial.phase = .editing
        let store = TestStore(initialState: initial) { WODScoringFeature() }

        await store.send(.view(.setStatus(.completed))) {
            $0.wodStatus = .completed
            $0.result.exercises[0].actualReps = "100"
        }
    }

    @Test("S6 · A distance set stores metres and leaves its reps at zero")
    func s6_distanceSetStoresMetres() async {
        var initial = Self.state(
            wodType: .strength,
            exercises: [
                ExerciseLogInput(
                    exerciseType: .running,
                    category: .cardio,
                    target: .meters(200),
                    sets: [SetEntry(reps: 0, meters: 200)]
                ),
            ]
        )
        initial.phase = .editing
        let store = TestStore(initialState: initial) { WODScoringFeature() }

        await store.send(.view(.updateSetReps(exerciseIndex: 0, setIndex: 0, text: "150"))) {
            $0.result.exercises[0].sets?[0].meters = 150
        }
    }

    /// A bar complex is typed once; every part row behind it receives the same reps and load.
    @Test("S21 · Reps and load typed once fill every part of the bar complex")
    func s21_oneEntryFillsEveryPart() async {
        let group = UUID()
        let parts = [ExerciseType.powerClean, .frontSquat, .pushPress, .thrusters].map {
            ExerciseLogInput(exerciseType: $0, complexGroup: group)
        }
        let store = TestStore(
            initialState: Self.state(wodType: .forTime, exercises: parts + [ExerciseLogInput(exerciseType: .toesToBar)])
        ) {
            WODScoringFeature()
        }

        await store.send(.view(.updateExerciseReps(exerciseIndex: 0, text: "7"))) {
            for index in 0...3 { $0.result.exercises[index].actualReps = "7" }
        }
        await store.send(.view(.updateExerciseWeight(exerciseIndex: 0, text: "40"))) {
            for index in 0...3 { $0.result.exercises[index].actualWeight = 40 }
        }
    }
}
