//
//  ResultScenariosTests.swift
//  WorkoutMirrorLiveTests
//
//  Created by Sebastian Ściuba
//

import Foundation
import SharedModels
import Testing

@testable import WorkoutMirrorLive

/// Every test here pins one decision from `PLANS/wyniki-treningu-scenariusze.md`,
/// and its name starts with the scenario it belongs to.
///
/// A failing test means a decision changed. Changing one needs a conversation and a
/// conscious choice first; then the plan and the test are updated together, never the test alone.
@MainActor
struct ResultScenariosTests {

    // MARK: - Fixtures

    /// The first card the Summary screen builds for a one-block plan.
    private static func freshCard(
        type: ExerciseWorkoutType,
        rounds: Int? = nil,
        timeCap: Int? = nil,
        exercises: [ExerciseSession]
    ) -> WODScoringFeature.State {
        let session = TrainingSession(
            date: .now,
            title: "Scenario",
            activity: .crossTraining,
            location: .indoor,
            warmUp: nil,
            workouts: [WorkoutSessionNew(name: "WOD", type: type, timeCap: timeCap, rounds: rounds, exercises: exercises)],
            coolDown: nil
        )
        return WorkoutResultsFeature.State.editable(trainingSession: session).cards.first!
    }

    /// A planned movement with only what a scenario cares about.
    private static func movement(
        _ type: ExerciseType,
        target: ExerciseTarget? = nil,
        plannedSets: [PlannedSet]? = nil,
        isMaxEffort: Bool = false,
        maxEffortUnit: SetUnit? = nil
    ) -> ExerciseSession {
        ExerciseSession(
            type: type,
            target: target,
            weight: nil,
            info: nil,
            plannedSets: plannedSets,
            isMaxEffort: isMaxEffort,
            maxEffortUnit: maxEffortUnit
        )
    }

    /// A card as it stands, for rules about its labels.
    private static func card(
        wodType: ExerciseWorkoutType,
        rounds: Int? = nil,
        capMinutes: Int? = nil,
        exercises: [ExerciseLogInput] = []
    ) -> WODScoringFeature.State {
        WODScoringFeature.State(
            wodIndex: 0,
            result: WorkoutSessionResult(name: "WOD", description: "", exercises: exercises),
            wodType: wodType,
            capMinutes: capMinutes,
            rounds: rounds
        )
    }

    // MARK: - Header chip

    @Test("S2 · A block of lifts is named Strength")
    func s2_strengthBlockChip() {
        let card = Self.card(wodType: .strength, exercises: [ExerciseLogInput(exerciseType: .backSquat)])
        #expect(card.chipTitle == String(localized: "Strength", bundle: .main))
    }

    @Test("S5 · Olympic weightlifting is named Weightlifting, not Strength")
    func s5_weightliftingChip() {
        let card = Self.card(wodType: .olympicWeightlifting, exercises: [ExerciseLogInput(exerciseType: .cleanAndJerk)])
        #expect(card.chipTitle == MovementCategory.olympicLifting.displayName)
    }

    @Test("S6 · Rounds of unloaded movements read as rounds, with the plain results button")
    func s6_roundsBlockIsNotStrength() {
        let card = Self.card(
            wodType: .strength,
            rounds: 3,
            exercises: [ExerciseLogInput(exerciseType: .running, category: .cardio), ExerciseLogInput(exerciseType: .pullUps)]
        )
        #expect(card.roundsBlockCount == 3)
        #expect(card.chipTitle == String(localized: "3 rounds", bundle: .main))
        #expect(card.emptyActionTitle == String(localized: "Enter results", bundle: .main))
    }

    @Test("S2 · A lone lift keeps the Enter sets button")
    func s2_loneLiftKeepsEnterSets() {
        let card = Self.card(wodType: .strength, exercises: [ExerciseLogInput(exerciseType: .backSquat)])
        #expect(card.roundsBlockCount == nil)
        #expect(card.emptyActionTitle == String(localized: "Enter sets", bundle: .main))
    }

    // MARK: - Cap text

    @Test("S10 · A For Time without a cap says No cap")
    func s10_noCapLabel() {
        #expect(Self.card(wodType: .forTime).capScoreText == String(localized: "No cap", bundle: .main))
    }

    @Test("S11 · A For Time with a cap shows it as a clock")
    func s11_capAsClock() {
        #expect(Self.card(wodType: .forTime, capMinutes: 15).capScoreText == "15:00")
    }

    // MARK: - Fresh card from the plan

    @Test("S7 · An EMOM's reps are multiplied by its rounds and prefilled")
    func s7_emomTargetTimesRounds() {
        let card = Self.freshCard(type: .emom, rounds: 12, exercises: [Self.movement(.kettlebellSnatch, target: .reps(10))])
        #expect(card.result.exercises[0].plannedReps == "120x")
        #expect(card.result.exercises[0].actualReps == "120x")
    }

    @Test("S7 · An EMOM's set scheme counts once per visit")
    func s7_emomSetSchemeTimesRounds() {
        let card = Self.freshCard(
            type: .emom,
            rounds: 4,
            exercises: [Self.movement(.sitUps, plannedSets: [PlannedSet(reps: 12)])]
        )
        #expect(card.result.exercises[0].plannedReps == "48")
    }

    @Test("S8 · A movement the plan does not count starts empty")
    func s8_uncountedMovementStartsEmpty() {
        let card = Self.freshCard(type: .emom, rounds: 4, exercises: [Self.movement(.pullUps, target: nil)])
        #expect(card.result.exercises[0].actualReps == nil)
    }

    @Test("S9 · A Tabata's total is not multiplied by its rounds")
    func s9_tabataTotalStaysWhole() {
        let card = Self.freshCard(type: .tabata, rounds: 8, exercises: [Self.movement(.airSquat, target: .reps(142))])
        #expect(card.result.exercises[0].plannedReps == "142x")
        #expect(card.result.exercises[0].actualReps == "142x")
    }

    @Test("S18 · A block of max calories starts empty and keeps its unit")
    func s18_maxCaloriesStartEmpty() {
        let card = Self.freshCard(
            type: .amrap,
            timeCap: 10,
            exercises: [
                Self.movement(.rowing, isMaxEffort: true, maxEffortUnit: .calories),
                Self.movement(.skiErg, isMaxEffort: true, maxEffortUnit: .calories),
            ]
        )
        #expect(card.result.exercises.allSatisfy { $0.actualReps == nil })
        #expect(card.result.exercises.allSatisfy { $0.maxEffortUnit == .calories })
    }

    // MARK: - Score entry

    @Test("S20 · Rounds with rest ask for a confirmation, nothing else")
    func s20_intervalsOnlyConfirm() {
        #expect(ExerciseWorkoutType.intervals.scoreEntryKind == .confirmation)
    }

    // MARK: - Bar complex

    @Test("S21 · The parts of one bar complex share a group, a repeat of it is another group")
    func s21_complexPartsShareAGroup() {
        let complex = ExerciseSession(
            type: .unknown,
            customName: "Bar complex",
            target: .reps(7),
            weight: nil,
            info: nil,
            complexParts: [.powerClean, .frontSquat, .pushPress, .thrusters]
        )
        let card = Self.freshCard(type: .forTime, timeCap: 16, exercises: [complex, Self.movement(.toesToBar, target: .reps(25)), complex])
        let rows = card.result.exercises
        #expect(rows.count == 9)
        #expect(Set(rows[0...3].compactMap(\.complexGroup)).count == 1)
        #expect(rows[4].complexGroup == nil)
        #expect(Set(rows[5...8].compactMap(\.complexGroup)).count == 1)
        #expect(rows[0].complexGroup != rows[5].complexGroup)
    }
}
