//
//  ExerciseTypeScanNamesTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba on 28/11/2026.
//

import Foundation
import Testing

@testable import SharedModels

/// Golden tests for the movement names a scanned board produces: what the matcher
/// resolves, what it must NOT resolve to the rowing ergometer, and how an unreadable
/// name travels through the mapper. Expectations are the behaviour we want; the cases
/// current code still gets wrong are wrapped in `withKnownIssue` and flip when fixed.
@Suite("Scanned board movement names")
struct ExerciseTypeScanNamesTests {

    // MARK: - Rowing ergometer versus rows with a different implement

    @Test(
        "A row with a dumbbell, rings or a body-weight bar is not the rowing ergometer",
        arguments: [
            "DB row", "DB rows", "dumbbell row", "single dumbbell row", "inverted row",
            "ring row", "gorilla row", "TRX row", "seal row", "kettlebell row",
            "1 arm dumbbell row", "1-arm DB row", "3 point dumbbell row", "2 arm row",
        ]
    )
    func otherRowsAreNotTheErgometer(rawName: String) {
        #expect(ExerciseType.matched(fromRawName: rawName) != .rowing, "\(rawName) became the rowing ergometer")
    }

    @Test(
        "A barbell or bent-over row stays a bent-over row",
        arguments: [
            "barbell row", "Barbell Row", "Barbell Rows", "BB row", "BB Rows", "bent over row",
            "bent-over row", "pendlay row", "Pendlay Row", "BOR", "bent over dumbbell row",
        ]
    )
    func barbellRowStaysBentOverRow(rawName: String) {
        #expect(ExerciseType.matched(fromRawName: rawName) == .bentOverRow)
    }

    @Test(
        "Calorie and distance rows are the rowing ergometer",
        arguments: [
            "Cal Row", "cal row", "500 m row", "500m row", "1000 m row", "1,000 m row",
            "2 km row", "2km row", "5 km row", "row", "rowing", "erg",
        ]
    )
    func ergometerRowsAreRowing(rawName: String) {
        #expect(ExerciseType.matched(fromRawName: rawName) == .rowing)
    }

    // MARK: - Bikes

    @Test(
        "A calorie bike line is the assault bike, whatever the brand word",
        arguments: ["Cal Echo Bike", "Cal Assault Bike", "Cal Air Bike", "Cal Bike", "20 Cal Echo Bike"]
    )
    func calorieBikeIsAssaultBike(rawName: String) {
        withKnownIssue("M-D2: hasSuffix(\"bike\") sends every uncatalogued bike line to outdoor cycling") {
            #expect(ExerciseType.matched(fromRawName: rawName) == .assaultBike, "\(rawName) did not become the assault bike")
        }
    }

    @Test(
        "Catalogued bike names keep their own movement",
        arguments: [
            ("Assault Bike", ExerciseType.assaultBike), ("Echo Bike", .assaultBike),
            ("Air Bike", .assaultBike), ("Bike Erg", .assaultBike), ("AB", .assaultBike),
            ("Bike", .cycling), ("Bicycle", .cycling), ("cycling", .cycling), ("10 km bike", .cycling),
        ]
    )
    func catalogedBikeNames(rawName: String, expected: ExerciseType) {
        #expect(ExerciseType.matched(fromRawName: rawName) == expected)
    }

    // MARK: - Ski erg and running

    @Test(
        "Ski erg spellings resolve to the ski erg",
        arguments: ["Ski", "SkiErg", "Ski Erg", "1000 m ski erg", "1000m skierg"]
    )
    func skiErgNames(rawName: String) {
        #expect(ExerciseType.matched(fromRawName: rawName) == .skiErg)
    }

    @Test(
        "Distance run spellings resolve to running",
        arguments: ["Run", "Running", "400 m run", "400m run", "800m run", "1 mile run", "5 km run"]
    )
    func runNames(rawName: String) {
        #expect(ExerciseType.matched(fromRawName: rawName) == .running)
    }

    // MARK: - Board shorthands

    @Test(
        "Coach shorthands written on a board resolve to their movement",
        arguments: [
            ("WB", ExerciseType.wallBalls), ("T2B", .toesToBar), ("DU", .doubleUnders),
            ("HSPU", .handstandPushUps), ("C2B", .chestToBarPullUps), ("KB swing", .kettlebellSwing),
            ("American swing", .kettlebellSwing), ("GHD", .ghdSitUps), ("TGU", .turkishGetUp),
            ("BMU", .barMuscleUps), ("RMU", .ringMuscleUps), ("OHS", .overheadSquat),
            ("DL", .deadlift), ("PC", .powerClean), ("S2O", .shoulderToOverhead), ("BJ", .boxJumps),
            ("FC", .farmersCarry), ("RDL", .romanianDeadlift), ("OHP", .shoulderPress),
            ("K2E", .kneesToElbows), ("SDHP", .sumoDeadliftHighPull), ("C&J", .cleanAndJerk),
            ("DB snatch", .dumbbellSnatch),
        ]
    )
    func shorthandsResolve(shorthand: String, expected: ExerciseType) {
        #expect(ExerciseType.matched(fromRawName: shorthand) == expected)
    }

    @Test(
        "A shorthand with an implement in front still reaches the movement",
        arguments: [
            ("American KB swing", ExerciseType.kettlebellSwing, Equipment.kettlebell),
            ("Russian KB swing", .kettlebellSwing, .kettlebell),
            ("DB thruster", .thrusters, .dumbbell),
        ]
    )
    func shorthandWithImplement(rawName: String, expected: ExerciseType, equipment: Equipment) {
        let resolved = ExerciseType.resolve(rawName: rawName)
        #expect(resolved.type == expected)
        #expect(resolved.equipment == equipment)
    }

    @Test(
        "The expanded names the prompt asks the model to write resolve",
        arguments: [
            ("wall balls", ExerciseType.wallBalls), ("toes to bar", .toesToBar),
            ("double unders", .doubleUnders), ("handstand push-ups", .handstandPushUps),
            ("chest to bar pull-ups", .chestToBarPullUps), ("kettlebell swing", .kettlebellSwing),
            ("american swing", .kettlebellSwing), ("ghd sit-ups", .ghdSitUps),
            ("turkish get-up", .turkishGetUp), ("bar muscle-ups", .barMuscleUps),
            ("overhead squat", .overheadSquat), ("burpee broad jump", .burpeeBroadJump),
            ("burpee box jump", .burpeeBoxJumps), ("burpee over bar", .burpeeOverBar),
            ("farmers carry", .farmersCarry), ("sled push", .sledPush), ("ski erg", .skiErg),
            ("box jump overs", .boxJumps), ("shoulder to overhead", .shoulderToOverhead),
        ]
    )
    func expandedNamesResolve(name: String, expected: ExerciseType) {
        #expect(ExerciseType.matched(fromRawName: name) == expected)
    }

    @Test(
        "Movements from the sample boards resolve to the catalog",
        arguments: [
            ("Front Squat", ExerciseType.frontSquat), ("Back Squat", .backSquat), ("T2B", .toesToBar),
            ("Box Step Over", .boxStepOvers), ("Burpees", .burpees), ("Thrusters", .thrusters),
            ("Pull-ups", .pullUps), ("Wall Balls", .wallBalls), ("Box Jumps", .boxJumps),
            ("Double unders", .doubleUnders), ("Sit-ups", .sitUps), ("Strict HSPU", .handstandPushUps),
            ("Barbell Row", .bentOverRow), ("KB swings", .kettlebellSwing), ("Cal Row", .rowing),
        ]
    )
    func sampleBoardMovements(rawName: String, expected: ExerciseType) {
        #expect(ExerciseType.matched(fromRawName: rawName) == expected)
    }

    @Test(
        "Case, hyphens and a plural s do not change the movement",
        arguments: ["wall balls", "WALL BALLS", "Wall-Balls", "wall ball", "Wall Balls "]
    )
    func spellingVariantsMatch(rawName: String) {
        #expect(ExerciseType.matched(fromRawName: rawName) == .wallBalls)
    }

    // MARK: - Unknown names

    @Test(
        "A name the catalog does not know comes back as unknown",
        arguments: ["XYZ", "wL", "qwerty", "Cal", "12/9", "400", "DB", "KB", "", "   "]
    )
    func unknownNamesStayUnknown(rawName: String) {
        let resolved = ExerciseType.resolve(rawName: rawName)
        #expect(resolved.type == .unknown)
        #expect(resolved.equipment == nil)
    }

    @Test(
        "An unreadable name keeps the board spelling as the custom name",
        arguments: [
            (name: "wL", rawName: "wL", expected: "wL"),
            (name: "XYZ", rawName: "XYZ", expected: "XYZ"),
            (name: "wl", rawName: "wL", expected: "wL"),
            (name: "xyz move", rawName: "", expected: "xyz move"),
        ]
    )
    func unknownKeepsBoardSpelling(name: String, rawName: String, expected: String) throws {
        let exercise = try Self.exercise(of: ScannedMovement(name: name, rawName: rawName, targetValue: 5))
        #expect(exercise.type == .unknown)
        #expect(exercise.customName == expected)
        #expect(exercise.target == .reps(5))
    }

    @Test("An unknown abbreviation is shown the way the board wrote it")
    func unknownAbbreviationDisplaysUnchanged() throws {
        let exercise = try Self.exercise(of: ScannedMovement(name: "XYZ", rawName: "XYZ", targetValue: 5))
        withKnownIssue("M-D4: displayName runs the custom name through capitalized, so XYZ shows as Xyz") {
            #expect(exercise.displayName == "XYZ")
        }
    }

    // MARK: - Mapper

    @Test("The board spelling is the fallback when the normalised name misses")
    func rawNameIsTheFallback() throws {
        let exercise = try Self.exercise(of: ScannedMovement(name: "bb row variation", rawName: "BB row", targetValue: 8))
        withKnownIssue("M-D3: resolve tries only name, rawName is never a fallback") {
            #expect(exercise.type == .bentOverRow)
        }
    }

    @Test("A Cal Echo Bike pair maps to the assault bike in calories with both numbers kept")
    func calEchoBikeLineMaps() throws {
        let movement = ScannedMovement(
            name: "cal echo bike", rawName: "Cal Echo Bike 20/15",
            targetValue: 20, targetUnit: .calories, targetValueWomen: 15
        )
        let exercise = try Self.exercise(of: movement)
        withKnownIssue("M-D2: hasSuffix(\"bike\") sends the calorie bike to outdoor cycling") {
            #expect(exercise.type == .assaultBike)
        }
        #expect(exercise.target == .calories(20))
        #expect(exercise.weight == nil)
        #expect(exercise.info?.contains("20/15 calories") == true)
    }

    @Test("A Cal Row pair maps to the rowing ergometer in calories without a weight")
    func calRowLineMaps() throws {
        let movement = ScannedMovement(
            name: "rowing", rawName: "Cal Row 15/12",
            targetValue: 15, targetUnit: .calories, targetValueWomen: 12
        )
        let exercise = try Self.exercise(of: movement)
        #expect(exercise.type == .rowing)
        #expect(exercise.target == .calories(15))
        #expect(exercise.weight == nil)
        #expect(exercise.info?.contains("15/12 calories") == true)
    }

    @Test("A dumbbell row from a board is not mapped onto the rowing ergometer")
    func dumbbellRowIsNotTheRower() throws {
        let exercise = try Self.exercise(of: ScannedMovement(name: "DB row", rawName: "DB row", targetValue: 10))
        #expect(exercise.type != .rowing)
    }

    // MARK: - Helpers

    /// Maps one movement through a one-block board and returns the exercise the plan gets.
    private static func exercise(of movement: ScannedMovement) throws -> ExerciseSession {
        let section = ScannedSection(kind: .conditioning, format: .amrap, timeCapMin: 10, movements: [movement])
        let board = ScannedBoard(boardKind: .wodDay, title: "Names", activity: "crossTraining", sections: [section])
        let plan = board.toTrainingSession(scanDate: Date(timeIntervalSince1970: 0))
        return try #require(plan.workouts.first?.exercises.first)
    }
}
