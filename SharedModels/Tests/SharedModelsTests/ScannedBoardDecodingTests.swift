//
//  ScannedBoardDecodingTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba on 28/11/2026.
//

import Foundation
import Testing

@testable import SharedModels

/// Golden tests for the server response: a complete reply of the current schema decodes
/// and maps to the expected plan, older replies keep decoding, bad values fail loudly,
/// and encoding then decoding gives the same board. Where a lenient decoder is clearly
/// wanted (a missing key that means "not on the board") the test is a known issue.
@Suite("Scanned board decoding")
struct ScannedBoardDecodingTests {

    // MARK: - A complete reply of the current schema

    @Test("A complete reply of the current schema decodes with every field")
    func completeResponseDecodes() throws {
        let board = try Self.decode(Self.currentResponse)

        #expect(board.boardKind == .mixed)
        #expect(board.title == "Saturday Class")
        #expect(board.activity == "crossTraining")
        #expect(board.classTimeCapMin == 60)
        #expect(board.sections.map(\.kind) == [.warmup, .strength, .conditioning, .conditioning, .cooldown])
        #expect(board.workoutSections.count == 3)

        let warmUp = board.sections[0]
        #expect(warmUp.format == .tabata)
        #expect(warmUp.workSec == 20)
        #expect(warmUp.restSec == 10)
        #expect(warmUp.roundCount == 8)
        #expect(warmUp.sideBlockFirst == true)
        #expect(warmUp.movements.first?.maxEffort == true)

        let wod = board.sections[2]
        #expect(wod.format == .forTime)
        #expect(wod.timeCapMin == 12)
        #expect(wod.repScheme == [21, 15, 9])
        #expect(wod.repSchemeContinues == false)
        #expect(wod.movements.map(\.segment) == [.buyIn, .round, .round])
        #expect(wod.movements[1].loads.map(\.tier) == [.rx, .rxPlus])
        #expect(wod.movements[1].loads.map(\.men) == [40, 50])
        #expect(wod.movements[2].alternatives == ["ring rows"])

        let calRow = board.sections[3].movements[0]
        #expect(calRow.rawName == "Cal Row")
        #expect(calRow.targetValue == 15)
        #expect(calRow.targetValueWomen == 12)
        #expect(calRow.targetUnit == .calories)

        let squat = board.sections[1].movements[0]
        #expect(squat.sets.count == 5)
        #expect(squat.sets.allSatisfy { $0.value == 5 && $0.load == 70 && $0.loadUnit == .percentOfMax })
        #expect(squat.restAfterSetSec == 120)

        #expect(board.sections[4].sideBlockFirst == nil)
    }

    @Test("A complete reply maps to the plan the athlete should see")
    func completeResponseMapsToPlan() throws {
        let scanDate = Date(timeIntervalSince1970: 1_000)
        let plan = try Self.decode(Self.currentResponse).toTrainingSession(scanDate: scanDate)

        #expect(plan.title == "Saturday Class")
        #expect(plan.date == scanDate)
        #expect(plan.activity == .crossTraining)
        #expect(plan.workouts.map(\.type) == [.strength, .forTime, .amrap])
        #expect(plan.workouts.map(\.name) == ["Back Squat", "WOD 1", "WOD 2"])

        let warmUp = try #require(plan.warmUp)
        #expect(warmUp.time == 10)
        #expect(warmUp.order == .blockFirst)
        #expect(warmUp.description == "Warm-up: 5 min easy row, then Tabata air squats")
        let warmUpBlock = try #require(warmUp.block)
        #expect(warmUpBlock.type == .tabata)
        #expect(warmUpBlock.rounds == 8)
        #expect(warmUpBlock.timeCap == 4)
        #expect(warmUpBlock.exercises.first?.type == .airSquat)
        #expect(warmUpBlock.exercises.first?.isMaxEffort == true)

        let coolDown = try #require(plan.coolDown)
        #expect(coolDown.time == 5)
        #expect(coolDown.description == "Stretch 5 min")
        #expect(coolDown.block == nil)
        #expect(coolDown.order == nil)

        let strength = plan.workouts[0]
        #expect(strength.notes?.contains("Class budget 60 min") == true)
        let squat = try #require(strength.exercises.first)
        #expect(squat.type == .backSquat)
        #expect(squat.plannedSets?.count == 5)
        #expect(squat.plannedSets?.allSatisfy { $0.reps == 5 && $0.percentOfMax == 70 } == true)
        #expect(squat.info?.contains("5×5 @ 70%") == true)
        #expect(squat.info?.contains("Rest: 120 s") == true)

        let ladder = plan.workouts[1]
        #expect(ladder.timeCap == 12)
        #expect(ladder.rounds == 3)
        #expect(ladder.repScheme == [21, 15, 9])
        #expect(ladder.exercises.map(\.type) == [.rowing, .thrusters, .pullUps])
        let buyIn = ladder.exercises[0]
        #expect(buyIn.segment == .buyIn)
        #expect(buyIn.target == .meters(1000))
        #expect(buyIn.plannedSets == nil)
        let thrusters = ladder.exercises[1]
        #expect(thrusters.plannedSets?.map(\.reps) == [21, 15, 9])
        #expect(thrusters.weight == WeightConfiguration(men: 40, women: 30))
        #expect(thrusters.loadTiers?.count == 2)
        #expect(thrusters.loadTiers?.last == LoadTier(tier: .rxPlus, men: 50, women: 35, unit: .kg))
        #expect(ladder.exercises[2].info?.contains("or ring rows") == true)

        let amrap = plan.workouts[2]
        #expect(amrap.timeCap == 10)
        #expect(amrap.rounds == nil)
        #expect(amrap.exercises.count == 5)
        let calRow = amrap.exercises[0]
        #expect(calRow.type == .rowing)
        #expect(calRow.target == .calories(15))
        #expect(calRow.weight == nil)
        #expect(calRow.info?.contains("15/12 calories") == true)
        let wallBalls = amrap.exercises[1]
        #expect(wallBalls.type == .wallBalls)
        #expect(wallBalls.target == .reps(12))
        #expect(wallBalls.weight == WeightConfiguration(men: 9, women: 6))
        let snatch = amrap.exercises[2]
        #expect(snatch.type == .dumbbellSnatch)
        #expect(snatch.loadTiers == [LoadTier(tier: .single, men: 22.5, women: 22.5, unit: .kg)])
        #expect(amrap.exercises[3].target == .meters(200))
        let unreadable = amrap.exercises[4]
        #expect(unreadable.type == .unknown)
        #expect(unreadable.customName == "wL")
    }

    @Test("Keys the app does not read, like the board copy, are ignored")
    func extraKeysAreIgnored() throws {
        let data = try Self.edited(at: [], remove: []) { $0["debugTrace"] = ["a": 1] }
        let board = try Self.decode(data)
        #expect(board.sections.count == 5)
    }

    @Test("An activity the app does not know falls back to cross training and an empty title to Workout")
    func unknownActivityAndEmptyTitleFallBack() throws {
        let data = try Self.edited(at: [], remove: []) {
            $0["activity"] = "parkour"
            $0["title"] = ""
        }
        let plan = try Self.decode(data).toTrainingSession(scanDate: Date(timeIntervalSince1970: 0))
        #expect(plan.activity == .crossTraining)
        #expect(plan.title == "Workout")
    }

    // MARK: - Older servers

    @Test("A reply without sideBlockFirst decodes and keeps the default warm-up layout")
    func missingSideBlockFirstDecodes() throws {
        let data = try Self.edited(at: ["sections"], remove: ["sideBlockFirst"])
        let board = try Self.decode(data)

        #expect(board.sections.allSatisfy { $0.sideBlockFirst == nil })
        let plan = board.toTrainingSession(scanDate: Date(timeIntervalSince1970: 0))
        let warmUp = try #require(plan.warmUp)
        #expect(warmUp.order == nil)
        #expect(warmUp.resolvedOrder == .notesFirst)
        #expect(warmUp.block?.type == .tabata)
    }

    @Test(
        "A reply from an earlier form, missing a newer section key, decodes with the old meaning",
        arguments: [
            ["sideBlockFirst"],
            ["repSchemeContinues"],
            ["runBeforeEachMeters"],
            ["sideBlockFirst", "repSchemeContinues", "runBeforeEachMeters"],
        ]
    )
    func missingNewerSectionKeysDecode(keys: [String]) throws {
        let full = try Self.decode(Self.currentResponse)
        let board = try Self.decode(try Self.edited(at: ["sections"], remove: keys))

        #expect(board.sections.allSatisfy { $0.repSchemeContinues == false })
        #expect(board.sections.allSatisfy { $0.runBeforeEachMeters == 0 })
        #expect(board.sections.map(\.repScheme) == full.sections.map(\.repScheme))
        #expect(board.sections.map(\.movements) == full.sections.map(\.movements))

        let plan = board.toTrainingSession(scanDate: Date(timeIntervalSince1970: 0))
        #expect(plan.workouts.allSatisfy { $0.openLadder == nil && $0.fitnessRun == nil })
    }

    @Test("A reply with the newer keys set keeps them through the mapper")
    func newerSectionKeysReachThePlan() throws {
        let data = try Self.edited(at: ["sections"], remove: []) { section in
            guard section["name"] as? String == "WOD 1" else { return }
            section["repScheme"] = [2, 4, 6]
            section["repSchemeContinues"] = true
            section["runBeforeEachMeters"] = 400
        }
        let plan = try Self.decode(data).toTrainingSession(scanDate: Date(timeIntervalSince1970: 0))
        let block = plan.workouts[1]
        #expect(block.openLadder == OpenLadderPlan(firstRung: 2, step: 2))
        #expect(block.fitnessRun == FitnessRunPlan(runMeters: 400))
        #expect(block.repScheme == nil)
    }

    // MARK: - Current strict behaviour

    @Test(
        "A missing key that has no sentinel meaning fails the whole decode",
        arguments: [
            (path: [String](), key: "boardKind"),
            (path: [], key: "title"),
            (path: [], key: "activity"),
            (path: [], key: "sections"),
            (path: ["sections"], key: "kind"),
            (path: ["sections"], key: "format"),
            (path: ["sections"], key: "movements"),
            (path: ["sections", "movements"], key: "name"),
            (path: ["sections", "movements", "sets"], key: "value"),
            (path: ["sections", "movements", "sets"], key: "unit"),
            (path: ["sections", "movements", "loads"], key: "tier"),
            (path: ["sections", "movements", "loads"], key: "men"),
            (path: ["sections", "movements", "loads"], key: "unit"),
        ]
    )
    func missingStructuralKeyThrows(path: [String], key: String) throws {
        let data = try Self.edited(at: path, remove: [key])
        #expect(throws: DecodingError.self) { try Self.decode(data) }
    }

    @Test(
        "A value outside the schema fails the decode instead of being guessed",
        arguments: [
            (path: [String](), key: "boardKind", fragment: "\"dinner\""),
            (path: ["sections"], key: "kind", fragment: "\"stretching\""),
            (path: ["sections"], key: "format", fragment: "\"crossfit\""),
            (path: ["sections", "movements"], key: "segment", fragment: "\"finisher\""),
            (path: ["sections", "movements"], key: "targetUnit", fragment: "\"miles\""),
            (path: ["sections", "movements", "sets"], key: "unit", fragment: "\"pounds\""),
            (path: ["sections", "movements", "sets"], key: "loadUnit", fragment: "\"pood\""),
            (path: ["sections", "movements", "loads"], key: "tier", fragment: "\"elite\""),
            (path: ["sections", "movements", "loads"], key: "unit", fragment: "\"stone\""),
        ]
    )
    func unknownEnumValueThrows(path: [String], key: String, fragment: String) throws {
        let data = try Self.edited(at: path, setting: key, toJSON: fragment)
        #expect(throws: DecodingError.self) { try Self.decode(data) }
    }

    @Test(
        "A null or wrongly typed field fails the decode",
        arguments: [
            (path: [String](), key: "title", fragment: "null"),
            (path: [], key: "classTimeCapMin", fragment: "null"),
            (path: ["sections"], key: "notes", fragment: "null"),
            (path: ["sections"], key: "timeCapMin", fragment: "null"),
            (path: ["sections"], key: "repScheme", fragment: "null"),
            (path: ["sections"], key: "timeCapMin", fragment: "\"12\""),
            (path: ["sections"], key: "everySec", fragment: "60.5"),
            (path: ["sections"], key: "roundCount", fragment: "2.5"),
            (path: ["sections", "movements"], key: "targetValue", fragment: "null"),
            (path: ["sections", "movements"], key: "rawName", fragment: "null"),
            (path: ["sections", "movements"], key: "sets", fragment: "null"),
            (path: ["sections", "movements"], key: "repRangeMax", fragment: "8.5"),
            (path: ["sections", "movements", "sets"], key: "load", fragment: "null"),
            (path: ["sections", "movements", "loads"], key: "men", fragment: "null"),
        ]
    )
    func nullOrWrongTypeThrows(path: [String], key: String, fragment: String) throws {
        let data = try Self.edited(at: path, setting: key, toJSON: fragment)
        #expect(throws: DecodingError.self) { try Self.decode(data) }
    }

    @Test("A null sideBlockFirst reads as no order")
    func nullSideBlockFirstIsNoOrder() throws {
        let data = try Self.edited(at: ["sections"], setting: "sideBlockFirst", toJSON: "null")
        let board = try Self.decode(data)
        #expect(board.sections.allSatisfy { $0.sideBlockFirst == nil })
    }

    // MARK: - Desired lenient behaviour

    @Test(
        "A section key that means not on the board decodes to its sentinel when missing",
        arguments: [
            "label", "name", "timeCapMin", "everySec", "workSec", "restSec", "roundCount", "repScheme",
            "restBetweenRoundsSec", "writtenDurationMin", "text", "notes", "uncertain",
        ]
    )
    func missingSectionSentinelKeyIsLenient(key: String) throws {
        let data = try Self.edited(at: ["sections"], remove: [key])
        try withKnownIssue("M-E1: ScannedSection.init(from:) reads only the three newest keys leniently") {
            let board = try Self.decode(data)
            #expect(board.sections.count == 5)
        } matching: { $0.error is DecodingError }
    }

    @Test(
        "A movement key that means not on the board decodes to its sentinel when missing",
        arguments: [
            "rawName", "segment", "targetValue", "targetUnit", "targetValueWomen", "repRangeMax",
            "perSide", "maxEffort", "sets", "loads", "restAfterSetSec", "alternatives",
        ]
    )
    func missingMovementSentinelKeyIsLenient(key: String) throws {
        let data = try Self.edited(at: ["sections", "movements"], remove: [key])
        try withKnownIssue("M-E1: ScannedMovement uses the synthesized Codable, every key is required") {
            let board = try Self.decode(data)
            #expect(board.sections.count == 5)
        } matching: { $0.error is DecodingError }
    }

    @Test(
        "A set or load key that means not written decodes to its sentinel when missing",
        arguments: [
            (path: ["sections", "movements", "sets"], key: "maxEffort"),
            (path: ["sections", "movements", "sets"], key: "load"),
            (path: ["sections", "movements", "sets"], key: "loadUnit"),
            (path: ["sections", "movements", "loads"], key: "women"),
        ]
    )
    func missingSetOrLoadSentinelKeyIsLenient(path: [String], key: String) throws {
        let data = try Self.edited(at: path, remove: [key])
        try withKnownIssue("M-E2: ScannedSet and ScannedLoad use the synthesized Codable, every key is required") {
            let board = try Self.decode(data)
            #expect(board.sections.count == 5)
        } matching: { $0.error is DecodingError }
    }

    @Test("A reply cut off mid-way never decodes into a partial plan")
    func truncatedReplyDoesNotDecode() {
        let truncated = String(Self.currentResponse.prefix(Self.currentResponse.count / 2))
        #expect(throws: DecodingError.self) {
            try Self.decode(truncated)
        }
    }

    @Test("A board with a section whose movements are null does not decode into a half plan")
    func nullMovementsDoNotDecode() throws {
        let data = try Self.edited(at: ["sections"]) { $0["movements"] = NSNull() }
        #expect(throws: DecodingError.self) {
            try Self.decode(data)
        }
    }

    @Test("A board without the class budget decodes with no budget")
    func missingClassBudgetIsLenient() throws {
        let data = try Self.edited(at: [], remove: ["classTimeCapMin"])
        withKnownIssue("M-E1: ScannedBoard uses the synthesized Codable, classTimeCapMin is required") {
            let board = try Self.decode(data)
            #expect(board.classTimeCapMin == 0)
        }
    }

    // MARK: - Round trip

    @Test("Encoding a decoded reply and decoding it again gives the same board")
    func decodedReplyRoundTrips() throws {
        let board = try Self.decode(Self.currentResponse)
        let again = try Self.decode(try JSONEncoder().encode(board))
        #expect(again == board)
    }

    @Test("A hand-built board with decimals, commas and unicode round-trips")
    func builtBoardRoundTrips() throws {
        let movement = ScannedMovement(
            name: "dumbbell snatch",
            rawName: "DB Snatch @ 22,5/15 ł",
            segment: .cashOut,
            targetValue: 12,
            targetUnit: .reps,
            targetValueWomen: 12,
            repRangeMax: 15,
            perSide: true,
            maxEffort: false,
            sets: [ScannedSet(value: 5, unit: .reps, load: 22.5, loadUnit: .kg), ScannedSet(value: 0, maxEffort: true)],
            loads: [ScannedLoad(tier: .rx, men: 22.5, women: 15, unit: .kg)],
            restAfterSetSec: 90,
            alternatives: ["dumbbell clean"]
        )
        let section = ScannedSection(
            label: "WOD 1", kind: .conditioning, name: "WOD 1", format: .emom, timeCapMin: 12.5, everySec: 90,
            roundCount: 8, repScheme: [3, 5, 7], repSchemeContinues: true, runBeforeEachMeters: 400,
            restBetweenRoundsSec: 60, writtenDurationMin: 12.5, notes: "Scale to 15 kg", uncertain: ["timeCapMin"],
            movements: [movement], sideBlockFirst: false
        )
        let board = ScannedBoard(boardKind: .wodDay, title: "Śniadanie", activity: "functional", classTimeCapMin: 45.5, sections: [section])

        let again = try Self.decode(try JSONEncoder().encode(board))
        #expect(again == board)
    }

    @Test("Every section format and kind survives a round trip under its schema name", arguments: ScannedSectionFormat.allCases)
    func everyFormatRoundTrips(format: ScannedSectionFormat) throws {
        let section = ScannedSection(kind: .conditioning, format: format)
        let board = ScannedBoard(boardKind: .wodDay, title: "T", activity: "crossTraining", sections: [section])
        let data = try JSONEncoder().encode(board)
        #expect(try Self.decode(data) == board)
        #expect(try Self.encodedValue("format", of: data, at: ["sections"]) == format.rawValue)
    }

    @Test("Every section kind survives a round trip", arguments: ScannedSectionKind.allCases)
    func everyKindRoundTrips(kind: ScannedSectionKind) throws {
        let section = ScannedSection(kind: kind)
        let board = ScannedBoard(boardKind: .mixed, title: "T", activity: "crossTraining", sections: [section])
        let data = try JSONEncoder().encode(board)
        #expect(try Self.decode(data) == board)
        #expect(try Self.encodedValue("kind", of: data, at: ["sections"]) == kind.rawValue)
    }

    @Test("The warm-up order survives a round trip in all three states", arguments: [nil, true, false] as [Bool?])
    func sideBlockFirstRoundTrips(order: Bool?) throws {
        let section = ScannedSection(kind: .warmup, text: "Easy row", sideBlockFirst: order)
        let board = ScannedBoard(boardKind: .mixed, title: "T", activity: "crossTraining", sections: [section])
        let again = try Self.decode(try JSONEncoder().encode(board))
        #expect(again.sections.first?.sideBlockFirst == order)
    }

    // MARK: - Contract with the server schema

    @Test("The keys the app writes are the keys the server schema requires")
    func encodedKeysMatchTheSchema() throws {
        let data = try JSONEncoder().encode(try Self.decode(Self.currentResponse))

        #expect(Self.hasKeys(try Self.encodedObjects(of: data, at: []), required: ["title", "classTimeCapMin", "sections", "boardKind", "activity"], allowed: Self.schemaBoardKeys))
        #expect(Self.hasKeys(try Self.encodedObjects(of: data, at: ["sections"]), required: Self.schemaSectionKeys, allowed: Self.schemaSectionKeys.union(["sideBlockFirst"])))
        #expect(Self.hasKeys(try Self.encodedObjects(of: data, at: ["sections", "movements"]), required: Self.schemaMovementKeys, allowed: Self.schemaMovementKeys))
        #expect(Self.hasKeys(try Self.encodedObjects(of: data, at: ["sections", "movements", "sets"]), required: Self.schemaSetKeys, allowed: Self.schemaSetKeys))
        #expect(Self.hasKeys(try Self.encodedObjects(of: data, at: ["sections", "movements", "loads"]), required: Self.schemaLoadKeys, allowed: Self.schemaLoadKeys))
    }

    @Test("A nil sideBlockFirst is left out of the encoded section")
    func nilSideBlockFirstIsOmitted() throws {
        let section = ScannedSection(kind: .strength)
        let board = ScannedBoard(boardKind: .strengthDay, title: "T", activity: "strengthTraining", sections: [section])
        let sections = try Self.encodedObjects(of: JSONEncoder().encode(board), at: ["sections"])
        #expect(Self.hasKeys(sections, required: Self.schemaSectionKeys, allowed: Self.schemaSectionKeys))
    }

    @Test("Swift enums carry exactly the values the server schema allows")
    func enumsMatchTheSchema() {
        #expect(Set(ScannedBoardKind.allCases.map(\.rawValue)) == ["strengthDay", "wodDay", "mixed", "notAWorkout"])
        #expect(Set(ScannedSectionKind.allCases.map(\.rawValue)) == ["warmup", "skill", "strength", "accessory", "conditioning", "mobility", "cooldown"])
        #expect(Set(ScannedSectionFormat.allCases.map(\.rawValue)) == ["none", "forTime", "amrap", "emom", "deathBy", "tabata", "intervals", "roundsUntimed", "maxEffort"])
        #expect(Set(ScannedTargetUnit.allCases.map(\.rawValue)) == ["reps", "seconds", "minutes", "meters", "km", "calories", "laps"])
        #expect(Set(MovementSegment.allCases.map(\.rawValue)) == ["buyIn", "round", "cashOut"])
        #expect(Set(SetUnit.allCases.map(\.rawValue)) == ["reps", "seconds", "meters", "calories"])
        #expect(Set(ScannedLoadUnit.allCases.map(\.rawValue)) == ["kg", "lb", "percentOfMax", "percentOfBodyWeight", "none"])
        #expect(Set(LoadTier.Tier.allCases.map(\.rawValue)) == ["single", "rx", "rxPlus", "pro", "scaled"])
        #expect(Set(LoadTier.Unit.allCases.map(\.rawValue)) == ["kg", "lb", "pood", "percentOfMax", "percentOfBodyWeight"])
    }

    @Test(
        "Every activity the server schema allows is one the app knows",
        arguments: ["crossTraining", "strengthTraining", "functional", "endurance", "boxing", "running", "cycling", "swimming", "walking"]
    )
    func schemaActivitiesAreKnown(activity: String) {
        #expect(WorkoutActivityType(rawValue: activity) != nil)
    }

    // MARK: - Schema key sets

    /// Required keys of the board object in `boardSchema.js`; `reading` is read by the server only.
    private static let schemaBoardKeys: Set<String> = ["reading", "title", "classTimeCapMin", "sections", "boardKind", "activity"]

    /// Required keys of a section in `boardSchema.js`; `sideBlockFirst` is added by the server after the model's reply.
    private static let schemaSectionKeys: Set<String> = [
        "label", "format", "timeCapMin", "everySec", "workSec", "restSec", "repScheme", "repSchemeContinues",
        "runBeforeEachMeters", "text", "movements", "roundCount", "restBetweenRoundsSec", "writtenDurationMin",
        "kind", "name", "notes", "uncertain",
    ]

    /// Required keys of a movement in `boardSchema.js`.
    private static let schemaMovementKeys: Set<String> = [
        "rawName", "name", "segment", "targetValue", "targetUnit", "targetValueWomen", "repRangeMax", "perSide",
        "maxEffort", "sets", "loads", "restAfterSetSec", "alternatives", "complexParts",
    ]

    /// Required keys of a set in `boardSchema.js`.
    private static let schemaSetKeys: Set<String> = ["value", "maxEffort", "unit", "load", "loadUnit"]

    /// Required keys of a load in `boardSchema.js`.
    private static let schemaLoadKeys: Set<String> = ["tier", "men", "women", "unit"]

    // MARK: - Helpers

    /// Decodes a reply the way the proxy client does.
    private static func decode(_ json: String) throws -> ScannedBoard {
        try decode(Data(json.utf8))
    }

    /// Decodes reply bytes the way the proxy client does.
    private static func decode(_ data: Data) throws -> ScannedBoard {
        try JSONDecoder().decode(ScannedBoard.self, from: data)
    }

    /// The current reply with every object at `path` edited; `path` names the nested arrays to walk, `[]` is the board.
    private static func edited(
        at path: [String],
        remove keys: [String],
        _ edit: (inout [String: Any]) -> Void = { _ in }
    ) throws -> Data {
        try edited(at: path) { object in
            for key in keys { object.removeValue(forKey: key) }
            edit(&object)
        }
    }

    /// The current reply with `key` set to a JSON fragment on every object at `path`.
    private static func edited(at path: [String], setting key: String, toJSON fragment: String) throws -> Data {
        let value = try JSONSerialization.jsonObject(with: Data(fragment.utf8), options: .fragmentsAllowed)
        return try edited(at: path) { $0[key] = value }
    }

    /// The current reply with `edit` applied to every object at `path`.
    private static func edited(at path: [String], _ edit: (inout [String: Any]) -> Void) throws -> Data {
        var root = try #require(JSONSerialization.jsonObject(with: Data(currentResponse.utf8)) as? [String: Any])
        apply(edit, to: &root, path: path[...])
        return try JSONSerialization.data(withJSONObject: root)
    }

    /// Walks the nested arrays named by `path` and edits each object it reaches.
    private static func apply(_ edit: (inout [String: Any]) -> Void, to object: inout [String: Any], path: ArraySlice<String>) {
        guard let key = path.first else {
            edit(&object)
            return
        }
        guard var children = object[key] as? [[String: Any]] else { return }
        for index in children.indices {
            apply(edit, to: &children[index], path: path.dropFirst())
        }
        object[key] = children
    }

    /// A string value of the first object reached by walking `path` through the encoded board.
    private static func encodedValue(_ key: String, of data: Data, at path: [String]) throws -> String? {
        try encodedObjects(of: data, at: path).first?[key] as? String
    }

    /// Every object reached by walking `path` through the encoded board; `[]` is the board itself.
    private static func encodedObjects(of data: Data, at path: [String]) throws -> [[String: Any]] {
        let root = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        var objects = [root]
        for key in path {
            objects = objects.flatMap { $0[key] as? [[String: Any]] ?? [] }
        }
        return objects
    }

    /// Whether there is at least one object and each carries every required key and nothing outside the allowed ones.
    private static func hasKeys(_ objects: [[String: Any]], required: Set<String>, allowed: Set<String>) -> Bool {
        !objects.isEmpty && objects.allSatisfy { object in
            let keys = Set(object.keys)
            return required.isSubset(of: keys) && keys.isSubset(of: allowed)
        }
    }

    /// A complete reply of the current schema: every required key on every object, as the model writes them.
    private static let currentResponse = #"""
    {
      "reading": "WARM-UP 10 min\nTABATA AIR SQUATS\nA) BACK SQUAT 5x5 @ 70%\nB) 21-15-9 THRUSTERS 40/30 PULL-UPS",
      "title": "Saturday Class",
      "classTimeCapMin": 60,
      "boardKind": "mixed",
      "activity": "crossTraining",
      "sections": [
        {
          "label": "",
          "format": "tabata",
          "timeCapMin": 4,
          "everySec": 0,
          "workSec": 20,
          "restSec": 10,
          "repScheme": [],
          "repSchemeContinues": false,
          "runBeforeEachMeters": 0,
          "text": "Warm-up: 5 min easy row, then Tabata air squats",
          "movements": [
            {
              "rawName": "AIR SQUATS",
              "name": "air squats",
              "segment": "round",
              "targetValue": 0,
              "targetUnit": "reps",
              "targetValueWomen": 0,
              "repRangeMax": 0,
              "perSide": false,
              "maxEffort": true,
              "sets": [],
              "loads": [],
              "restAfterSetSec": 0,
              "alternatives": []
            }
          ],
          "roundCount": 8,
          "restBetweenRoundsSec": 0,
          "writtenDurationMin": 10,
          "kind": "warmup",
          "name": "Warm-up",
          "notes": "",
          "uncertain": [],
          "sideBlockFirst": true
        },
        {
          "label": "A)",
          "format": "none",
          "timeCapMin": 0,
          "everySec": 0,
          "workSec": 0,
          "restSec": 0,
          "repScheme": [],
          "repSchemeContinues": false,
          "runBeforeEachMeters": 0,
          "text": "",
          "movements": [
            {
              "rawName": "BACK SQUAT",
              "name": "back squat",
              "segment": "round",
              "targetValue": 0,
              "targetUnit": "reps",
              "targetValueWomen": 0,
              "repRangeMax": 0,
              "perSide": false,
              "maxEffort": false,
              "sets": [
                { "value": 5, "maxEffort": false, "unit": "reps", "load": 70, "loadUnit": "percentOfMax" },
                { "value": 5, "maxEffort": false, "unit": "reps", "load": 70, "loadUnit": "percentOfMax" },
                { "value": 5, "maxEffort": false, "unit": "reps", "load": 70, "loadUnit": "percentOfMax" },
                { "value": 5, "maxEffort": false, "unit": "reps", "load": 70, "loadUnit": "percentOfMax" },
                { "value": 5, "maxEffort": false, "unit": "reps", "load": 70, "loadUnit": "percentOfMax" }
              ],
              "loads": [],
              "restAfterSetSec": 120,
              "alternatives": []
            }
          ],
          "roundCount": 0,
          "restBetweenRoundsSec": 0,
          "writtenDurationMin": 0,
          "kind": "strength",
          "name": "Back Squat",
          "notes": "",
          "uncertain": []
        },
        {
          "label": "B)",
          "format": "forTime",
          "timeCapMin": 12,
          "everySec": 0,
          "workSec": 0,
          "restSec": 0,
          "repScheme": [21, 15, 9],
          "repSchemeContinues": false,
          "runBeforeEachMeters": 0,
          "text": "",
          "movements": [
            {
              "rawName": "1000 m row",
              "name": "rowing",
              "segment": "buyIn",
              "targetValue": 1000,
              "targetUnit": "meters",
              "targetValueWomen": 0,
              "repRangeMax": 0,
              "perSide": false,
              "maxEffort": false,
              "sets": [],
              "loads": [],
              "restAfterSetSec": 0,
              "alternatives": []
            },
            {
              "rawName": "THRUSTERS 40/30",
              "name": "thrusters",
              "segment": "round",
              "targetValue": 0,
              "targetUnit": "reps",
              "targetValueWomen": 0,
              "repRangeMax": 0,
              "perSide": false,
              "maxEffort": false,
              "sets": [],
              "loads": [
                { "tier": "rx", "men": 40, "women": 30, "unit": "kg" },
                { "tier": "rxPlus", "men": 50, "women": 35, "unit": "kg" }
              ],
              "restAfterSetSec": 0,
              "alternatives": []
            },
            {
              "rawName": "PULL-UPS",
              "name": "pull-ups",
              "segment": "round",
              "targetValue": 0,
              "targetUnit": "reps",
              "targetValueWomen": 0,
              "repRangeMax": 0,
              "perSide": false,
              "maxEffort": false,
              "sets": [],
              "loads": [],
              "restAfterSetSec": 0,
              "alternatives": ["ring rows"]
            }
          ],
          "roundCount": 0,
          "restBetweenRoundsSec": 0,
          "writtenDurationMin": 0,
          "kind": "conditioning",
          "name": "WOD 1",
          "notes": "",
          "uncertain": []
        },
        {
          "label": "C)",
          "format": "amrap",
          "timeCapMin": 10,
          "everySec": 0,
          "workSec": 0,
          "restSec": 0,
          "repScheme": [],
          "repSchemeContinues": false,
          "runBeforeEachMeters": 0,
          "text": "",
          "movements": [
            {
              "rawName": "Cal Row",
              "name": "rowing",
              "segment": "round",
              "targetValue": 15,
              "targetUnit": "calories",
              "targetValueWomen": 12,
              "repRangeMax": 0,
              "perSide": false,
              "maxEffort": false,
              "sets": [],
              "loads": [],
              "restAfterSetSec": 0,
              "alternatives": []
            },
            {
              "rawName": "Wall Balls 9/6",
              "name": "wall balls",
              "segment": "round",
              "targetValue": 12,
              "targetUnit": "reps",
              "targetValueWomen": 0,
              "repRangeMax": 0,
              "perSide": false,
              "maxEffort": false,
              "sets": [],
              "loads": [
                { "tier": "rx", "men": 9, "women": 6, "unit": "kg" }
              ],
              "restAfterSetSec": 0,
              "alternatives": []
            },
            {
              "rawName": "DB Snatch @ 22,5",
              "name": "dumbbell snatch",
              "segment": "round",
              "targetValue": 10,
              "targetUnit": "reps",
              "targetValueWomen": 0,
              "repRangeMax": 0,
              "perSide": false,
              "maxEffort": false,
              "sets": [],
              "loads": [
                { "tier": "single", "men": 22.5, "women": 22.5, "unit": "kg" }
              ],
              "restAfterSetSec": 0,
              "alternatives": []
            },
            {
              "rawName": "200 m Run",
              "name": "running",
              "segment": "round",
              "targetValue": 200,
              "targetUnit": "meters",
              "targetValueWomen": 0,
              "repRangeMax": 0,
              "perSide": false,
              "maxEffort": false,
              "sets": [],
              "loads": [],
              "restAfterSetSec": 0,
              "alternatives": []
            },
            {
              "rawName": "wL",
              "name": "wL",
              "segment": "round",
              "targetValue": 5,
              "targetUnit": "reps",
              "targetValueWomen": 0,
              "repRangeMax": 0,
              "perSide": false,
              "maxEffort": false,
              "sets": [],
              "loads": [],
              "restAfterSetSec": 0,
              "alternatives": []
            }
          ],
          "roundCount": 0,
          "restBetweenRoundsSec": 0,
          "writtenDurationMin": 0,
          "kind": "conditioning",
          "name": "WOD 2",
          "notes": "",
          "uncertain": ["targetValueWomen"]
        },
        {
          "label": "",
          "format": "none",
          "timeCapMin": 0,
          "everySec": 0,
          "workSec": 0,
          "restSec": 0,
          "repScheme": [],
          "repSchemeContinues": false,
          "runBeforeEachMeters": 0,
          "text": "Stretch 5 min",
          "movements": [],
          "roundCount": 0,
          "restBetweenRoundsSec": 0,
          "writtenDurationMin": 5,
          "kind": "cooldown",
          "name": "Cool-down",
          "notes": "",
          "uncertain": [],
          "sideBlockFirst": null
        }
      ]
    }
    """#
}
