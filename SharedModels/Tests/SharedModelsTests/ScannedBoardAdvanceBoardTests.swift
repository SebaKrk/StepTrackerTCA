//
//  ScannedBoardAdvanceBoardTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba on 10/12/2026.
//

import Foundation
import Testing

@testable import SharedModels

/// The handwritten "ADVANCE" board: the reader's reply as it came back, run through the mapper.
@Suite("Scanned board: ADVANCE")
struct ScannedBoardAdvanceBoardTests {

    // MARK: - Blocks

    @Test("The reply decodes and maps to four blocks in board order")
    func mapsFourBlocks() throws {
        let workouts = try Self.workouts()

        #expect(workouts.count == 4)
        #expect(workouts.map(\.exercises.count) == [2, 2, 2, 4])
    }

    @Test("B is a 6 min EMOM: toes to bar 8 of 8-12, power snatch with an Rx and an Rx+ load")
    func emomBKeepsWhatWasRead() throws {
        let block = try Self.workouts()[1]
        let toesToBar = try #require(block.exercises.first)
        let snatch = try #require(block.exercises.last)

        #expect(block.type == .emom)
        #expect(block.timeCap == 6)
        #expect(block.everySeconds == 60)
        #expect(toesToBar.type == .toesToBar)
        #expect(toesToBar.target == .reps(8))
        #expect(toesToBar.info?.contains("8-12 reps") == true)
        #expect(snatch.type == .powerSnatch)
        #expect(snatch.target == .reps(5))
        #expect(snatch.weight?.men == 50)
        #expect(snatch.weight?.women == 30)
        #expect(snatch.loadTiers?.map(\.tier) == [.rx, .rxPlus])
        #expect(snatch.loadTiers?.last?.men == 60)
        #expect(snatch.loadTiers?.last?.women == 45)
    }

    @Test("B1 is a 6 min EMOM: handstand push-ups 4 of 4-8, power clean at 60/35 kg")
    func emomB1KeepsWhatWasRead() throws {
        let block = try Self.workouts()[2]
        let pushUps = try #require(block.exercises.first)
        let clean = try #require(block.exercises.last)

        #expect(block.type == .emom)
        #expect(block.timeCap == 6)
        #expect(pushUps.type == .handstandPushUps)
        #expect(pushUps.target == .reps(4))
        #expect(pushUps.info?.contains("4-8 reps") == true)
        #expect(clean.type == .powerClean)
        #expect(clean.weight?.men == 60)
        #expect(clean.weight?.women == 35)
    }

    @Test("B2 is a 4 min AMRAP with an open 2-4-6-8 ladder over four movements")
    func amrapKeepsItsOpenLadder() throws {
        let block = try Self.workouts()[3]

        #expect(block.type == .amrap)
        #expect(block.timeCap == 4)
        #expect(block.openLadder?.firstRung == 2)
        #expect(block.openLadder?.step == 2)
        #expect(block.exercises.map(\.type) == [.toesToBar, .powerSnatch, .handstandPushUps, .powerClean])
    }

    // MARK: - Known issues

    @Test("Each block's name keeps the board's marker: A, B, B1, B2")
    func blockNamesKeepMarkers() throws {
        let names = try Self.workouts().map(\.name)

        withKnownIssue("The mapper prefers the reader's name over the board's label") {
            #expect(names.map { $0.hasPrefix("A") || $0.hasPrefix("B") } == [true, true, true, true])
        }
    }

    // MARK: - Loads across blocks

    @Test("B2's barbell movements carry the load written in B and B1, and say where from")
    func amrapCarriesEarlierLoads() throws {
        let workouts = try Self.workouts()
        let block = workouts[3]
        let snatch = try #require(block.exercises.first { $0.type == .powerSnatch })
        let clean = try #require(block.exercises.first { $0.type == .powerClean })
        let bodyweight = block.exercises.filter { $0.type == .toesToBar || $0.type == .handstandPushUps }

        #expect(snatch.weight?.men == 50)
        #expect(snatch.weight?.women == 30)
        #expect(snatch.loadTiers?.map(\.tier) == [.rx, .rxPlus])
        #expect(snatch.info?.contains(workouts[1].name) == true)
        #expect(clean.weight?.men == 60)
        #expect(clean.weight?.women == 35)
        #expect(clean.info?.contains(workouts[2].name) == true)
        #expect(bodyweight.allSatisfy { $0.weight == nil && $0.loadTiers == nil && $0.info == nil })
    }

    // MARK: - Helpers

    /// The board's workout blocks, mapped the way a scan maps them.
    private static func workouts() throws -> [WorkoutSessionNew] {
        let board = try JSONDecoder().decode(ScannedBoard.self, from: Data(reply.utf8))
        return board.toTrainingSession(scanDate: Date(timeIntervalSince1970: 0)).workouts
    }

    /// The reader's reply for the "ADVANCE" board, as the app stored it after the scan.
    private static let reply = #"""
    {
        "activity": "crossTraining",
        "boardKind": "mixed",
        "classTimeCapMin": 0,
        "sections": [
            {
                "everySec": 150,
                "format": "intervals",
                "kind": "strength",
                "label": "A.",
                "movements": [
                    {
                        "alternatives": [],
                        "complexParts": [],
                        "loads": [
                            {
                                "men": 60,
                                "tier": "rx",
                                "unit": "kg",
                                "women": 30
                            }
                        ],
                        "maxEffort": false,
                        "name": "thrusters",
                        "perSide": false,
                        "rawName": "THRUSTERS @ 60 kg ++ / 30 kg ++",
                        "repRangeMax": 0,
                        "restAfterSetSec": 0,
                        "segment": "round",
                        "sets": [
                            {
                                "load": 60,
                                "loadUnit": "kg",
                                "maxEffort": false,
                                "unit": "reps",
                                "value": 3
                            }
                        ],
                        "targetUnit": "reps",
                        "targetValue": 3,
                        "targetValueWomen": 0
                    },
                    {
                        "alternatives": [],
                        "complexParts": [],
                        "loads": [
                            {
                                "men": 15,
                                "tier": "rx",
                                "unit": "kg",
                                "women": 30
                            }
                        ],
                        "maxEffort": false,
                        "name": "chest-to-bar pull-ups",
                        "perSide": false,
                        "rawName": "STRICT C2B @ + 15-30 kg",
                        "repRangeMax": 0,
                        "restAfterSetSec": 0,
                        "segment": "round",
                        "sets": [],
                        "targetUnit": "reps",
                        "targetValue": 3,
                        "targetValueWomen": 0
                    }
                ],
                "name": "Thrusters",
                "notes": "Ka\u017cdy wpis co 2:30, 5 rund. Ruchy wykonywane strict.",
                "repScheme": [],
                "repSchemeContinues": false,
                "restBetweenRoundsSec": 0,
                "restSec": 0,
                "roundCount": 5,
                "runBeforeEachMeters": 0,
                "text": "",
                "timeCapMin": 0,
                "uncertain": [
                    "loads"
                ],
                "workSec": 0,
                "writtenDurationMin": 0
            },
            {
                "everySec": 60,
                "format": "emom",
                "kind": "conditioning",
                "label": "B.",
                "movements": [
                    {
                        "alternatives": [],
                        "complexParts": [],
                        "loads": [],
                        "maxEffort": false,
                        "name": "toes to bar",
                        "perSide": false,
                        "rawName": "T2B x 8-12 + 5 P. SNATCH",
                        "repRangeMax": 12,
                        "restAfterSetSec": 0,
                        "segment": "round",
                        "sets": [],
                        "targetUnit": "reps",
                        "targetValue": 8,
                        "targetValueWomen": 0
                    },
                    {
                        "alternatives": [],
                        "complexParts": [],
                        "loads": [
                            {
                                "men": 50,
                                "tier": "rx",
                                "unit": "kg",
                                "women": 30
                            },
                            {
                                "men": 60,
                                "tier": "rxPlus",
                                "unit": "kg",
                                "women": 45
                            }
                        ],
                        "maxEffort": false,
                        "name": "power snatch",
                        "perSide": false,
                        "rawName": "P. SNATCH (50-60 kg / 30-45 kg)",
                        "repRangeMax": 0,
                        "restAfterSetSec": 120,
                        "segment": "round",
                        "sets": [],
                        "targetUnit": "reps",
                        "targetValue": 5,
                        "targetValueWomen": 0
                    }
                ],
                "name": "WOD 1",
                "notes": "Odpoczynek 2 min po bloku.",
                "repScheme": [],
                "repSchemeContinues": false,
                "restBetweenRoundsSec": 0,
                "restSec": 0,
                "roundCount": 0,
                "runBeforeEachMeters": 0,
                "text": "",
                "timeCapMin": 6,
                "uncertain": [
                    "loads"
                ],
                "workSec": 0,
                "writtenDurationMin": 0
            },
            {
                "everySec": 60,
                "format": "emom",
                "kind": "conditioning",
                "label": "B1.",
                "movements": [
                    {
                        "alternatives": [],
                        "complexParts": [],
                        "loads": [],
                        "maxEffort": false,
                        "name": "handstand push-ups",
                        "perSide": false,
                        "rawName": "HSPU x 4-8 + 5 P. CLEAN @ 60 kg / 35 kg",
                        "repRangeMax": 8,
                        "restAfterSetSec": 0,
                        "segment": "round",
                        "sets": [],
                        "targetUnit": "reps",
                        "targetValue": 4,
                        "targetValueWomen": 0
                    },
                    {
                        "alternatives": [],
                        "complexParts": [],
                        "loads": [
                            {
                                "men": 60,
                                "tier": "rx",
                                "unit": "kg",
                                "women": 35
                            }
                        ],
                        "maxEffort": false,
                        "name": "power clean",
                        "perSide": false,
                        "rawName": "P. CLEAN @ 60 kg / 35 kg",
                        "repRangeMax": 0,
                        "restAfterSetSec": 0,
                        "segment": "round",
                        "sets": [],
                        "targetUnit": "reps",
                        "targetValue": 5,
                        "targetValueWomen": 0
                    }
                ],
                "name": "WOD 2",
                "notes": "",
                "repScheme": [],
                "repSchemeContinues": false,
                "restBetweenRoundsSec": 0,
                "restSec": 0,
                "roundCount": 0,
                "runBeforeEachMeters": 0,
                "text": "",
                "timeCapMin": 6,
                "uncertain": [
                    "loads"
                ],
                "workSec": 0,
                "writtenDurationMin": 0
            },
            {
                "everySec": 0,
                "format": "amrap",
                "kind": "conditioning",
                "label": "B2.",
                "movements": [
                    {
                        "alternatives": [],
                        "complexParts": [],
                        "loads": [],
                        "maxEffort": false,
                        "name": "toes to bar",
                        "perSide": false,
                        "rawName": "T2B",
                        "repRangeMax": 0,
                        "restAfterSetSec": 0,
                        "segment": "round",
                        "sets": [],
                        "targetUnit": "reps",
                        "targetValue": 0,
                        "targetValueWomen": 0
                    },
                    {
                        "alternatives": [],
                        "complexParts": [],
                        "loads": [],
                        "maxEffort": false,
                        "name": "power snatch",
                        "perSide": false,
                        "rawName": "P.S",
                        "repRangeMax": 0,
                        "restAfterSetSec": 0,
                        "segment": "round",
                        "sets": [],
                        "targetUnit": "reps",
                        "targetValue": 0,
                        "targetValueWomen": 0
                    },
                    {
                        "alternatives": [],
                        "complexParts": [],
                        "loads": [],
                        "maxEffort": false,
                        "name": "handstand push-ups",
                        "perSide": false,
                        "rawName": "HSPU",
                        "repRangeMax": 0,
                        "restAfterSetSec": 0,
                        "segment": "round",
                        "sets": [],
                        "targetUnit": "reps",
                        "targetValue": 0,
                        "targetValueWomen": 0
                    },
                    {
                        "alternatives": [],
                        "complexParts": [],
                        "loads": [],
                        "maxEffort": false,
                        "name": "power clean",
                        "perSide": false,
                        "rawName": "P.CLEAN",
                        "repRangeMax": 0,
                        "restAfterSetSec": 0,
                        "segment": "round",
                        "sets": [],
                        "targetUnit": "reps",
                        "targetValue": 0,
                        "targetValueWomen": 0
                    }
                ],
                "name": "WOD 3",
                "notes": "Rosn\u0105ca drabinka , wszystkie ruchy w ka\u017cdej rundzie.",
                "repScheme": [
                    2,
                    4,
                    6,
                    8
                ],
                "repSchemeContinues": true,
                "restBetweenRoundsSec": 0,
                "restSec": 0,
                "roundCount": 0,
                "runBeforeEachMeters": 0,
                "text": "",
                "timeCapMin": 4,
                "uncertain": [
                    "repScheme"
                ],
                "workSec": 0,
                "writtenDurationMin": 0
            }
        ],
        "title": "ADVANCE"
    }
    """#
}
