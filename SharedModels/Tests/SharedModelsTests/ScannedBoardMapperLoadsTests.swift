//
//  ScannedBoardMapperLoadsTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba on 28/11/2026.
//

import Foundation
import Testing

@testable import SharedModels

/// Golden tests: loads written as kg, lb, pood or percent must reach the plan without drifting between rows and tiers.
@Suite("Scanned board mapper loads")
struct ScannedBoardMapperLoadsTests {

    // MARK: - Helpers

    /// The weight as kilograms, men and women.
    private func kilograms(_ configuration: WeightConfiguration?) -> (men: Double?, women: Double?) {
        (configuration?.men, configuration?.women)
    }

    /// The block weight and the tier value a pound load becomes.
    private func lbConversion(of pounds: Double) throws -> (rows: Double, tier: Double) {
        let movement = ScannedMovement(
            name: "Back Squat",
            sets: [ScannedSet(value: 5, load: pounds, loadUnit: .lb)],
            loads: [ScannedLoad(tier: .single, men: pounds, women: 0, unit: .lb)]
        )
        let exercise = try ScannedBoardBuilders.exercise(movement)
        let rows = try #require(exercise.plannedSets?.first?.suggestedWeight)
        let tier = try #require(kilograms(exercise.weight).men)
        return (rows, tier)
    }

    // MARK: - Tiers keep what was written

    @Test(
        "Load tiers keep the written amount and unit untouched",
        arguments: [
            (LoadTier.Unit.kg, 22.5, 15.0),
            (.kg, 52.5, 40.0),
            (.lb, 95.0, 65.0),
            (.lb, 135.0, 95.0),
            (.pood, 1.5, 1.0),
            (.percentOfMax, 80.0, 0.0),
            (.percentOfBodyWeight, 60.0, 40.0),
        ]
    )
    func tiersKeepTheWrittenAmount(unit: LoadTier.Unit, men: Double, women: Double) throws {
        let movement = ScannedMovement(name: "Thruster", loads: [ScannedLoad(tier: .rx, men: men, women: women, unit: unit)])
        let exercise = try ScannedBoardBuilders.exercise(movement)

        #expect(exercise.loadTiers == [LoadTier(tier: .rx, men: men, women: women > 0 ? women : nil, unit: unit)])
    }

    @Test("Single, Rx, Rx+ and Pro tiers all reach the plan in the written order")
    func allTiersReachThePlan() throws {
        let movement = ScannedMovement(
            name: "Thruster",
            loads: [
                ScannedLoad(tier: .single, men: 40, women: 30, unit: .kg),
                ScannedLoad(tier: .rx, men: 43, women: 30, unit: .kg),
                ScannedLoad(tier: .rxPlus, men: 52.5, women: 35, unit: .kg),
                ScannedLoad(tier: .pro, men: 61, women: 43, unit: .kg),
            ]
        )
        let tiers = try #require(try ScannedBoardBuilders.exercise(movement).loadTiers)

        #expect(tiers.map(\.tier) == [.single, .rx, .rxPlus, .pro])
        #expect(tiers.map(\.men) == [40, 43, 52.5, 61])
        #expect(tiers.map(\.women) == [30, 30, 35, 43])
    }

    @Test(
        "The block weight comes from Rx, then a single load, then the first tier",
        arguments: [
            ([ScannedLoad(tier: .scaled, men: 30, women: 20, unit: .kg), ScannedLoad(tier: .rx, men: 43, women: 30, unit: .kg)], 43.0),
            ([ScannedLoad(tier: .rxPlus, men: 61, women: 43, unit: .kg), ScannedLoad(tier: .single, men: 40, women: 30, unit: .kg)], 40.0),
            ([ScannedLoad(tier: .pro, men: 70, women: 52, unit: .kg), ScannedLoad(tier: .rxPlus, men: 61, women: 43, unit: .kg)], 70.0),
            ([ScannedLoad(tier: .single, men: 43, women: 30, unit: .kg)], 43.0),
        ]
    )
    func weightFollowsTheTierPriority(loads: [ScannedLoad], expectedMen: Double) throws {
        let exercise = try ScannedBoardBuilders.exercise(ScannedMovement(name: "Thruster", loads: loads))

        #expect(kilograms(exercise.weight).men == expectedMen)
        #expect(exercise.loadTiers?.count == loads.count)
    }

    @Test("A men-only load gives both genders the same weight, a women-only load leaves the men empty")
    func oneSidedLoads() throws {
        let menOnly = try ScannedBoardBuilders.exercise(
            ScannedMovement(name: "Deadlift", loads: [ScannedLoad(tier: .single, men: 100, women: 0, unit: .kg)])
        )
        let womenOnly = try ScannedBoardBuilders.exercise(
            ScannedMovement(name: "Deadlift", loads: [ScannedLoad(tier: .single, men: 0, women: 60, unit: .kg)])
        )

        #expect(menOnly.weight == WeightConfiguration(men: 100, women: 100))
        #expect(menOnly.loadTiers == [LoadTier(tier: .single, men: 100, women: nil, unit: .kg)])
        #expect(womenOnly.weight == WeightConfiguration(men: nil, women: 60))
        #expect(womenOnly.loadTiers == [LoadTier(tier: .single, men: nil, women: 60, unit: .kg)])
    }

    // MARK: - Half kilos

    @Test(
        "A half-kilo load stays within half a kilo of what the board says",
        arguments: [(22.5, 15.0), (52.5, 35.0), (17.5, 12.5), (32.5, 22.5)]
    )
    func halfKiloLoadStaysClose(men: Double, women: Double) throws {
        let movement = ScannedMovement(name: "Thruster", loads: [ScannedLoad(tier: .rx, men: men, women: women, unit: .kg)])
        let weight = kilograms(try ScannedBoardBuilders.exercise(movement).weight)

        #expect(abs((weight.men ?? 0) - men) <= 0.5)
        #expect(abs((weight.women ?? 0) - women) <= 0.5)
    }

    @Test(
        "A half-kilo load keeps its half kilo in the block weight",
        arguments: [(22.5, 15.0), (52.5, 35.0), (17.5, 12.5), (32.5, 22.5)]
    )
    func halfKiloLoadKeepsPrecision(men: Double, women: Double) throws {
        let movement = ScannedMovement(name: "Thruster", loads: [ScannedLoad(tier: .rx, men: men, women: women, unit: .kg)])
        let weight = kilograms(try ScannedBoardBuilders.exercise(movement).weight)

        #expect(weight.men == men)
        #expect(weight.women == women)
    }

    @Test("Half-kilo loads in written sets keep their half kilo", arguments: [22.5, 52.5, 17.5, 102.5])
    func halfKiloSetLoadIsExact(load: Double) throws {
        let movement = ScannedMovement(name: "Thruster", sets: [ScannedSet(value: 5, load: load, loadUnit: .kg)])
        let exercise = try ScannedBoardBuilders.exercise(movement)

        #expect(exercise.plannedSets?.first?.suggestedWeight == load)
        #expect(exercise.plannedSets?.first?.percentOfMax == nil)
    }

    // MARK: - Pounds and pood

    @Test("Pounds in rows and in tiers agree when the conversion is not near a half", arguments: [95.0, 135.0, 185.0, 225.0])
    func poundsAgreeBetweenRowsAndTiers(pounds: Double) throws {
        let converted = try lbConversion(of: pounds)
        let exact = pounds * 0.45359237

        #expect(abs(converted.rows - exact) <= 0.5)
        #expect(abs(converted.tier - exact) <= 0.5)
        #expect(converted.rows == converted.tier)
    }

    @Test("Pounds in rows and in tiers use one conversion", arguments: [45.0, 100.0, 155.0])
    func poundsUseOneConversion(pounds: Double) throws {
        let converted = try lbConversion(of: pounds)
        let exact = pounds * 0.45359237

        #expect(abs(converted.rows - exact) <= 0.5)
        #expect(abs(converted.tier - exact) <= 0.5)
        #expect(converted.rows == converted.tier)
    }

    @Test(
        "A pood load becomes sixteen kilograms per pood",
        arguments: [(1.5, 1.0, 24.0, 16.0), (1.0, 0.75, 16.0, 12.0), (2.0, 1.5, 32.0, 24.0)]
    )
    func poodBecomesKilograms(men: Double, women: Double, expectedMen: Double, expectedWomen: Double) throws {
        let movement = ScannedMovement(name: "Kettlebell Swing", loads: [ScannedLoad(tier: .rx, men: men, women: women, unit: .pood)])
        let exercise = try ScannedBoardBuilders.exercise(movement)
        let weight = kilograms(exercise.weight)

        #expect(weight.men == expectedMen)
        #expect(weight.women == expectedWomen)
        #expect(exercise.loadTiers?.first?.unit == .pood)
        #expect(exercise.loadTiers?.first?.men == men)
    }

    // MARK: - Percent loads

    @Test(
        "A percent load never becomes a block weight",
        arguments: [(LoadTier.Unit.percentOfMax, 80.0), (.percentOfBodyWeight, 60.0)]
    )
    func percentLoadHasNoWeight(unit: LoadTier.Unit, amount: Double) throws {
        let movement = ScannedMovement(name: "Back Squat", loads: [ScannedLoad(tier: .single, men: amount, women: 0, unit: unit)])
        let exercise = try ScannedBoardBuilders.exercise(movement)

        #expect(exercise.weight == nil)
        #expect(exercise.loadTiers == [LoadTier(tier: .single, men: amount, women: nil, unit: unit)])
    }

    @Test(
        "A written set load lands in the right field of the planned set",
        arguments: [
            (ScannedLoadUnit.kg, 80.0, 80.0 as Double?, nil as Double?),
            (.kg, 22.5, 22.5, nil),
            (.percentOfMax, 85.0, nil, 85.0),
            (.percentOfBodyWeight, 80.0, nil, nil),
            (.none, 0.0, nil, nil),
        ]
    )
    func setLoadLandsInTheRightField(unit: ScannedLoadUnit, load: Double, suggested: Double?, percent: Double?) throws {
        let movement = ScannedMovement(name: "Back Squat", sets: [ScannedSet(value: 5, load: load, loadUnit: unit)])
        let set = try #require(try ScannedBoardBuilders.exercise(movement).plannedSets?.first)

        #expect(set.suggestedWeight == suggested)
        #expect(set.percentOfMax == percent)
    }

    @Test("A set load in pounds becomes kilograms within half a kilo", arguments: [95.0, 135.0, 225.0])
    func setLoadInPoundsBecomesKilograms(pounds: Double) throws {
        let movement = ScannedMovement(name: "Back Squat", sets: [ScannedSet(value: 5, load: pounds, loadUnit: .lb)])
        let set = try #require(try ScannedBoardBuilders.exercise(movement).plannedSets?.first)
        let suggested = try #require(set.suggestedWeight)

        #expect(abs(suggested - pounds * 0.45359237) <= 0.5)
        #expect(set.percentOfMax == nil)
    }

    @Test(
        "A written percent load is named in the summary",
        arguments: [(ScannedLoadUnit.percentOfMax, "3 @ 85%"), (.percentOfBodyWeight, "3 @ 85% BW")]
    )
    func percentLoadIsNamedInTheSummary(unit: ScannedLoadUnit, expected: String) throws {
        let movement = ScannedMovement(name: "Back Squat", sets: [ScannedSet(value: 3, load: 85, loadUnit: unit)])

        #expect(try ScannedBoardBuilders.exercise(movement).info?.contains(expected) == true)
    }

    @Test("A percent-of-body-weight set has a field of its own in the planned set")
    func bodyWeightPercentHasItsOwnField() {
        let hasField = Mirror(reflecting: PlannedSet(reps: 5)).children.contains { $0.label == "percentOfBodyWeight" }

        withKnownIssue("M-A6: percent of body weight lives only in the info text, PlannedSet has no field for it") {
            #expect(hasField)
        }
    }

    // MARK: - Loads beside targets

    @Test(
        "A load beside a distance, time or rep target changes neither the target nor its unit",
        arguments: [
            ("Farmer Carry", ScannedTargetUnit.meters, 40.0, ExerciseTarget.meters(40)),
            ("Sandbag Hold", .seconds, 60.0, .seconds(60)),
            ("Wall Ball", .reps, 20.0, .reps(20)),
        ]
    )
    func loadBesideTargetKeepsTheTarget(name: String, unit: ScannedTargetUnit, value: Double, expected: ExerciseTarget) throws {
        let movement = ScannedMovement(
            name: name,
            targetValue: value,
            targetUnit: unit,
            loads: [ScannedLoad(tier: .single, men: 20, women: 14, unit: .kg)]
        )
        let exercise = try ScannedBoardBuilders.exercise(movement)

        #expect(exercise.target == expected)
        #expect(exercise.weight == WeightConfiguration(men: 20, women: 14))
        #expect(exercise.info == nil)
    }

    // MARK: - Loads across blocks

    @Test("A lift with its own load in a later block keeps it")
    func ownLoadIsNotOverwritten() throws {
        let workouts = try Self.twoBlocks(later: ScannedMovement(name: "Power Clean", targetValue: 3, loads: [ScannedLoad(tier: .rx, men: 70, women: 45, unit: .kg)]))
        let later = try #require(workouts.last?.exercises.first)

        #expect(later.weight == WeightConfiguration(men: 70, women: 45))
        #expect(later.info == nil)
    }

    @Test("A lift with written sets in a later block gets no carried load")
    func writtenSetsGetNoCarriedLoad() throws {
        let workouts = try Self.twoBlocks(later: ScannedMovement(name: "Power Clean", sets: [ScannedSet(value: 3), ScannedSet(value: 3)]))
        let later = try #require(workouts.last?.exercises.first)

        #expect(later.weight == nil)
        #expect(later.loadTiers == nil)
    }

    @Test("A lift without a load in a later block takes the earlier one")
    func laterLiftTakesEarlierLoad() throws {
        let workouts = try Self.twoBlocks(later: ScannedMovement(name: "Power Clean"))
        let later = try #require(workouts.last?.exercises.first)

        #expect(later.weight == WeightConfiguration(men: 60, women: 35))
        #expect(later.info?.isEmpty == false)
    }

    @Test("A load written with other equipment does not carry: kettlebell goblet squats lend nothing to goblet squats")
    func otherEquipmentDoesNotCarry() throws {
        let first = ScannedMovement(name: "Kettlebell Goblet Squats", targetValue: 10, loads: [ScannedLoad(tier: .rx, men: 24, women: 16, unit: .kg)])
        let workouts = try Self.twoBlocks(first: first, later: ScannedMovement(name: "Goblet Squats"))
        let later = try #require(workouts.last?.exercises.first)

        #expect(workouts.first?.exercises.first?.type == later.type)
        #expect(later.weight == nil)
    }

    @Test("A percent load does not carry, since it means nothing without the athlete's max")
    func percentLoadDoesNotCarry() throws {
        let first = ScannedMovement(name: "Power Clean", targetValue: 5, loads: [ScannedLoad(tier: .single, men: 70, women: 70, unit: .percentOfMax)])
        let workouts = try Self.twoBlocks(first: first, later: ScannedMovement(name: "Power Clean"))
        let later = try #require(workouts.last?.exercises.first)

        #expect(later.weight == nil)
        #expect(later.loadTiers == nil)
    }

    /// A first block holding `first` (power clean at 60/35 kg by default), then a second block holding `later`.
    private static func twoBlocks(
        first: ScannedMovement = ScannedMovement(name: "Power Clean", targetValue: 5, loads: [ScannedLoad(tier: .rx, men: 60, women: 35, unit: .kg)]),
        later: ScannedMovement
    ) throws -> [WorkoutSessionNew] {
        let board = ScannedBoard(
            boardKind: .wodDay,
            title: "Test board",
            activity: "crossTraining",
            sections: [
                ScannedBoardBuilders.section(kind: .conditioning, format: .emom, timeCapMin: 6, movements: [first]),
                ScannedBoardBuilders.section(kind: .conditioning, format: .amrap, timeCapMin: 4, movements: [later])
            ]
        )
        let workouts = board.toTrainingSession(scanDate: Date(timeIntervalSince1970: 0)).workouts
        try #require(workouts.count == 2)
        return workouts
    }

    // MARK: - Alternatives and rest

    @Test("A strength ladder keeps its alternative and its rest in the movement info")
    func ladderKeepsAlternativeAndRest() throws {
        let squat = ScannedMovement(name: "Back Squat", restAfterSetSec: 120, alternatives: ["Front Squat", "Goblet Squat"])
        let exercise = try ScannedBoardBuilders.exercise(squat, repScheme: [5, 3, 1])
        let info = exercise.info ?? ""

        #expect(exercise.plannedSets?.map(\.reps) == [5, 3, 1])
        #expect(info.contains("Rest: 120 s"))
        #expect(info.contains("or Front Squat / Goblet Squat"))
    }

    @Test("An alternative has a field of its own on the exercise")
    func alternativesHaveTheirOwnField() {
        let exercise = ExerciseSession(type: .unknown, target: nil, weight: nil, info: nil)
        let hasField = Mirror(reflecting: exercise).children.contains { $0.label == "alternatives" }

        withKnownIssue("M-F3: alternatives live only as text in the info line, ExerciseSession has no field for them") {
            #expect(hasField)
        }
    }

    // MARK: - Per side

    @Test("A per-side movement keeps the flag on written sets, on a ladder and on a plain target")
    func perSideSurvivesEveryShape() throws {
        let withSets = try ScannedBoardBuilders.exercise(
            ScannedMovement(
                name: "Bulgarian Split Squat",
                perSide: true,
                sets: Array(repeating: ScannedSet(value: 8, load: 20, loadUnit: .kg), count: 3)
            )
        )
        let withLadder = try ScannedBoardBuilders.exercise(
            ScannedMovement(name: "Lunge", perSide: true),
            kind: .conditioning,
            format: .forTime,
            repScheme: [21, 15, 9]
        )
        let withTarget = try ScannedBoardBuilders.exercise(ScannedMovement(name: "Lunge", targetValue: 10, perSide: true))

        #expect(withSets.perSide)
        #expect(withSets.plannedSets?.count == 3)
        #expect(withLadder.perSide)
        #expect(withLadder.plannedSets?.map(\.reps) == [21, 15, 9])
        #expect(withTarget.perSide)
        #expect(withTarget.target == .reps(10))
    }

    @Test("A movement not written per side is not per side")
    func perSideIsOffByDefault() throws {
        let exercise = try ScannedBoardBuilders.exercise(ScannedMovement(name: "Lunge", targetValue: 10))

        #expect(!exercise.perSide)
    }

    @Test(
        "An equal pair on a per-side movement is one amount in every unit",
        arguments: [
            ("Lunge", ScannedTargetUnit.reps, 10.0, ExerciseTarget.reps(10), false),
            ("Lunge", .reps, 10.0, .reps(10), true),
            ("Side Plank", .seconds, 30.0, .seconds(30), false),
            ("Side Plank", .seconds, 30.0, .seconds(30), true),
            ("Single Arm Carry", .meters, 20.0, .meters(20), false),
            ("Single Arm Carry", .meters, 20.0, .meters(20), true),
        ]
    )
    func equalPairPerSide(name: String, unit: ScannedTargetUnit, value: Double, expected: ExerciseTarget, womenCopied: Bool) throws {
        let movement = ScannedMovement(name: name, targetValue: value, targetUnit: unit, targetValueWomen: womenCopied ? value : 0, perSide: true)
        let exercise = try ScannedBoardBuilders.exercise(movement)

        #expect(exercise.perSide)
        #expect(exercise.target == expected)
        #expect(exercise.info == nil)
    }
}
