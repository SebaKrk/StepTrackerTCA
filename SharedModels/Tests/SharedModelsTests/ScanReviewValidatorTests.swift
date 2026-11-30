//
//  ScanReviewValidatorTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba on 28/11/2026.
//

import Foundation
import Testing

@testable import SharedModels

/// Golden specification of the scan validator: what a scanned board must be flagged for,
/// and, as important, what must pass silently. Unit families (reps, calories, meters,
/// seconds, heights) are covered everywhere a rule looks at numbers.
@Suite("Scan review validator")
struct ScanReviewValidatorTests {

    // MARK: - Hard findings

    @Test("A photo that is not a workout is an empty plan, even when sections came back")
    func notAWorkoutIsAnEmptyPlan() {
        let board = Self.board([Self.wod([Self.movement("Thrusters", reps: 10)])], kind: .notAWorkout)
        let plan = board.toTrainingSession()

        let findings = ScanReviewValidator.hardFindings(board: board, plan: plan)

        #expect(findings.map(\.kind) == [.emptyPlan])
        #expect(findings.first?.blockId == nil)
        #expect(findings.first?.severity == .hard)
    }

    @Test("A board with only warm-up and cool-down text has no workouts and is an empty plan")
    func noWorkoutsIsAnEmptyPlan() {
        let board = Self.board([
            ScannedSection(kind: .warmup, text: "10 min easy"),
            ScannedSection(kind: .cooldown, text: "stretch"),
        ])
        let plan = board.toTrainingSession()

        let findings = ScanReviewValidator.hardFindings(board: board, plan: plan)

        #expect(findings.map(\.kind) == [.emptyPlan])
        #expect(findings.first?.blockName == plan.title)
    }

    @Test("A board without any section is an empty plan")
    func noSectionsIsAnEmptyPlan() {
        let board = Self.board([])

        let findings = ScanReviewValidator.hardFindings(board: board, plan: board.toTrainingSession())

        #expect(findings.map(\.kind) == [.emptyPlan])
    }

    @Test("A block without movements is flagged by its own id and name")
    func emptyBlockIsFlagged() throws {
        let board = Self.board([
            Self.strength("Back Squat", movements: [Self.movement("Back Squat", reps: 5)]),
            ScannedSection(kind: .strength, name: "Empty Block"),
        ])
        let plan = board.toTrainingSession()

        let findings = ScanReviewValidator.hardFindings(board: board, plan: plan)

        let finding = try #require(findings.first)
        #expect(findings.count == 1)
        #expect(finding.kind == .emptyBlock)
        #expect(finding.blockId == plan.workouts[1].id)
        #expect(finding.blockName == "Empty Block")
        #expect(finding.severity == .hard)
    }

    @Test("Every empty block gets its own finding")
    func everyEmptyBlockIsFlagged() {
        let board = Self.board([
            ScannedSection(kind: .strength, name: "First"),
            Self.wod([Self.movement("Burpees", reps: 10)]),
            ScannedSection(kind: .conditioning, name: "Second", format: .amrap, timeCapMin: 10),
        ])

        let findings = ScanReviewValidator.hardFindings(board: board, plan: board.toTrainingSession())

        #expect(findings.map(\.blockName) == ["First", "Second"])
    }

    @Test("A board with movements in every block has no hard findings")
    func cleanBoardHasNoHardFindings() {
        let board = Self.board([Self.wod([Self.movement("Thrusters", reps: 10)])])

        #expect(ScanReviewValidator.hardFindings(board: board, plan: board.toTrainingSession()).isEmpty)
    }

    @Test("An empty accessory section next to good blocks is not a hard stop")
    func emptyAccessorySectionIsNotAHardStop() {
        let board = Self.board([
            Self.strength("Back Squat", movements: [Self.movement("Back Squat", reps: 5)]),
            ScannedSection(label: "B)", kind: .accessory, name: "Accessory"),
        ])
        let plan = board.toTrainingSession()

        let findings = ScanReviewValidator.hardFindings(board: board, plan: plan)

        #expect(plan.workouts.count == 2)
        #expect(!findings.contains { $0.blockName == "Back Squat" })
        withKnownIssue("M-C4: one movement-less section is an emptyBlock and ends the whole scan") {
            #expect(findings.allSatisfy { $0.severity != .hard })
        }
    }

    // MARK: - Board findings

    @Test(
        "A timed block without a cap on the board gets the default and a confirmation",
        arguments: [
            (ScannedSectionFormat.amrap, 15),
            (.emom, 12),
            (.tabata, 4),
        ]
    )
    func defaultTimeCapIsReported(format: ScannedSectionFormat, expectedMinutes: Int) throws {
        let board = Self.board([Self.wod([Self.movement("Burpees", reps: 10)], format: format, timeCapMin: 0)])
        let plan = board.toTrainingSession()

        let findings = ScanReviewValidator.boardFindings(board: board, fixes: [], plan: plan)

        let finding = try #require(findings.first)
        #expect(findings.count == 1)
        #expect(finding.kind == .defaultTimeCapApplied(minutes: expectedMinutes))
        #expect(finding.blockId == plan.workouts[0].id)
        #expect(finding.severity == .needsConfirmation)
    }

    @Test(
        "A cap written on the board is never reported as a default",
        arguments: [ScannedSectionFormat.amrap, .emom, .tabata]
    )
    func writtenCapIsNotADefault(format: ScannedSectionFormat) {
        let board = Self.board([Self.wod([Self.movement("Burpees", reps: 10)], format: format, timeCapMin: 12)])

        let findings = ScanReviewValidator.boardFindings(board: board, fixes: [], plan: board.toTrainingSession())

        #expect(findings.isEmpty)
    }

    @Test("Untimed set work and a For Time block never get a default cap finding")
    func blocksWithoutATimerGetNoDefaultCap() {
        let board = Self.board([
            Self.strength("Back Squat", movements: [Self.movement("Back Squat", reps: 5)]),
            Self.wod([Self.movement("Thrusters", reps: 10)], format: .forTime, timeCapMin: 0),
        ])

        let findings = ScanReviewValidator.boardFindings(board: board, fixes: [], plan: board.toTrainingSession())

        #expect(findings.isEmpty)
    }

    @Test("A field the model marked as uncertain becomes one confirmation per field, in order")
    func uncertainFieldsAreReported() {
        let board = Self.board([
            Self.wod(
                [Self.movement("Thrusters", reps: 10)],
                format: .amrap,
                timeCapMin: 12,
                uncertain: ["timeCapMin", "targetValueWomen"]
            ),
        ])
        let plan = board.toTrainingSession()

        let findings = ScanReviewValidator.boardFindings(board: board, fixes: [], plan: plan)

        #expect(findings.map(\.kind) == [.uncertainField(field: "timeCapMin"), .uncertainField(field: "targetValueWomen")])
        #expect(findings.allSatisfy { $0.blockId == plan.workouts[0].id })
        #expect(findings.allSatisfy { $0.severity == .needsConfirmation })
    }

    @Test("Fixes are attached to the block at their section index, ignoring warm-up sections")
    func fixesMapOntoWorkoutBlocksByPosition() {
        let board = Self.board([
            ScannedSection(kind: .warmup, text: "jog"),
            Self.strength("Back Squat", movements: [Self.movement("Back Squat", reps: 5)]),
            Self.wod([Self.movement("Thrusters", reps: 10)], format: .amrap, timeCapMin: 12),
        ])
        let plan = board.toTrainingSession()

        let findings = ScanReviewValidator.boardFindings(
            board: board,
            fixes: [(sectionIndex: 1, kind: .duplicateBlockName)],
            plan: plan
        )

        #expect(findings.map(\.kind) == [.duplicateBlockName])
        #expect(findings.first?.blockId == plan.workouts[1].id)
        #expect(findings.first?.severity == .info)
    }

    @Test("A fix pointing past the last block is dropped instead of crashing")
    func fixOutOfRangeIsDropped() {
        let board = Self.board([Self.wod([Self.movement("Thrusters", reps: 10)], format: .amrap, timeCapMin: 12)])

        let findings = ScanReviewValidator.boardFindings(
            board: board,
            fixes: [(sectionIndex: 5, kind: .ladderAndRoundsBothSet)],
            plan: board.toTrainingSession()
        )

        #expect(findings.isEmpty)
    }

    @Test("Normalizing a board with a ladder plus rounds and a repeated name yields info findings on the right blocks")
    func normalizedFixesBecomeInfoFindings() {
        let board = Self.board([
            Self.wod([Self.movement("Thrusters", reps: 0)], format: .forTime, timeCapMin: 8, name: "WOD", repScheme: [21, 15, 9], roundCount: 3),
            Self.wod([Self.movement("Burpees", reps: 10)], format: .amrap, timeCapMin: 10, name: "WOD"),
        ])
        let normalized = board.normalized()
        let plan = normalized.board.toTrainingSession()

        let findings = ScanReviewValidator.boardFindings(board: normalized.board, fixes: normalized.fixes, plan: plan)

        #expect(findings.map(\.kind) == [.ladderAndRoundsBothSet, .duplicateBlockName])
        #expect(findings[0].blockId == plan.workouts[0].id)
        #expect(findings[1].blockId == plan.workouts[1].id)
        #expect(findings.allSatisfy { !$0.isOpen })
    }

    // MARK: - Plan findings: structure

    @Test("A For Time block without a cap is flagged")
    func forTimeWithoutCapIsFlagged() throws {
        let board = Self.board([Self.wod([Self.movement("Thrusters", reps: 10)], format: .forTime, timeCapMin: 0)])
        let plan = board.toTrainingSession()

        let findings = ScanReviewValidator.planFindings(plan)

        let finding = try #require(findings.first)
        #expect(findings.count == 1)
        #expect(finding.kind == .forTimeWithoutCap)
        #expect(finding.blockId == plan.workouts[0].id)
        #expect(finding.severity == .needsConfirmation)
    }

    @Test("A For Time block with a written cap is not flagged")
    func forTimeWithCapIsClean() {
        let board = Self.board([Self.wod([Self.movement("Thrusters", reps: 10)], format: .forTime, timeCapMin: 8)])

        #expect(ScanReviewValidator.planFindings(board.toTrainingSession()).isEmpty)
    }

    @Test(
        "An EMOM cap that is not a whole number of its cadence needs a fix",
        arguments: [
            (10.0, 90, 90),
            (11.0, 120, 120),
            (7.0, 90, 90),
        ]
    )
    func emomCapNotMultipleIsFlagged(capMinutes: Double, everySeconds: Int, expected: Int) throws {
        let board = Self.board([
            Self.wod([Self.movement("Burpees", reps: 10)], format: .emom, timeCapMin: capMinutes, everySec: everySeconds),
        ])

        let findings = ScanReviewValidator.planFindings(board.toTrainingSession())

        let finding = try #require(findings.first)
        #expect(findings.count == 1)
        #expect(finding.kind == .emomCapNotMultiple(everySeconds: expected))
        #expect(finding.severity == .needsFix)
    }

    @Test(
        "An EMOM cap that fits its cadence is clean",
        arguments: [
            (12.0, 60),
            (10.0, 120),
            (15.0, 90),
            (12.0, 90),
        ]
    )
    func emomCapMultipleIsClean(capMinutes: Double, everySeconds: Int) {
        let board = Self.board([
            Self.wod([Self.movement("Burpees", reps: 10)], format: .emom, timeCapMin: capMinutes, everySec: everySeconds),
        ])

        #expect(ScanReviewValidator.planFindings(board.toTrainingSession()).isEmpty)
    }

    @Test("A block that holds both a ladder and rounds is reported by the normalizer, not the plan rules")
    func ladderAndRoundsIsNotAPlanRule() {
        let board = Self.board([
            Self.wod([Self.movement("Thrusters", reps: 0)], format: .forTime, timeCapMin: 8, repScheme: [21, 15, 9], roundCount: 3),
        ])

        let kinds = ScanReviewValidator.planFindings(board.normalized().board.toTrainingSession()).map(\.kind)

        #expect(!kinds.contains(.ladderAndRoundsBothSet))
    }

    // MARK: - Plan findings: movements

    @Test("An unrecognized movement name keeps its raw name and needs a confirmation")
    func unknownMovementIsFlagged() throws {
        let board = Self.board([
            Self.wod(
                [
                    ScannedMovement(name: "flibbertigibbet", rawName: "FLIBBER 10", targetValue: 10),
                    Self.movement("Burpees", reps: 10),
                ],
                format: .amrap,
                timeCapMin: 10
            ),
        ])
        let plan = board.toTrainingSession()

        let findings = ScanReviewValidator.planFindings(plan)

        let finding = try #require(findings.first)
        #expect(findings.count == 1)
        #expect(finding.kind == .unknownMovement(rawName: "FLIBBER 10"))
        #expect(finding.severity == .needsConfirmation)
        #expect(finding.exerciseId == plan.workouts[0].exercises[0].id)
        #expect(finding.exerciseName == plan.workouts[0].exercises[0].displayName)
    }

    @Test("Catalog movements pass without an unknownMovement finding")
    func knownMovementsAreNotFlagged() {
        let board = Self.board([
            Self.wod(
                ["Thrusters", "Wall Balls", "Pull-ups", "Burpees", "Box Jumps", "Plank"].map { Self.movement($0, reps: 10) },
                format: .amrap,
                timeCapMin: 12
            ),
        ])

        #expect(ScanReviewValidator.planFindings(board.toTrainingSession()).isEmpty)
    }

    // MARK: - Plan findings: loads

    @Test(
        "A load above 300 kg is a read error, in every unit the board can write it in",
        arguments: [
            (ScannedLoad(tier: .rx, men: 350, women: 0, unit: .kg), 350),
            (ScannedLoad(tier: .single, men: 800, women: 0, unit: .lb), 363),
            (ScannedLoad(tier: .rx, men: 20, women: 15, unit: .pood), 320),
            (ScannedLoad(tier: .rx, men: 30, women: 400, unit: .kg), 400),
        ]
    )
    func loadTooHeavyFromLoads(load: ScannedLoad, expectedKilograms: Int) throws {
        let board = Self.board([
            Self.wod([ScannedMovement(name: "Thrusters", rawName: "Thrusters", targetValue: 10, loads: [load])], format: .amrap, timeCapMin: 10),
        ])
        let plan = board.toTrainingSession()

        let findings = ScanReviewValidator.planFindings(plan)

        let finding = try #require(findings.first)
        #expect(findings.count == 1)
        #expect(finding.kind == .loadTooHeavy(kilograms: expectedKilograms))
        #expect(finding.severity == .needsFix)
        #expect(finding.exerciseId == plan.workouts[0].exercises[0].id)
    }

    @Test(
        "A heavy load inside a set scheme is a read error too",
        arguments: [
            (ScannedLoadUnit.kg, 350.0, 350),
            (.lb, 800.0, 363),
        ]
    )
    func loadTooHeavyFromSets(unit: ScannedLoadUnit, value: Double, expectedKilograms: Int) {
        let sets = [ScannedSet(value: 5, unit: .reps, load: value, loadUnit: unit)]
        let board = Self.board([
            Self.strength("Back Squat", movements: [ScannedMovement(name: "Back Squat", rawName: "Back Squat", sets: sets)]),
        ])

        let kinds = ScanReviewValidator.planFindings(board.toTrainingSession()).map(\.kind)

        #expect(kinds == [.loadTooHeavy(kilograms: expectedKilograms)])
    }

    @Test("The 300 kg ceiling itself is allowed, one kilogram above it is not")
    func ceilingBoundary() {
        func kinds(men: Double) -> [ScanFindingKind] {
            let load = ScannedLoad(tier: .rx, men: men, women: 0, unit: .kg)
            let board = Self.board([
                Self.wod([ScannedMovement(name: "Thrusters", rawName: "Thrusters", targetValue: 1, loads: [load])], format: .amrap, timeCapMin: 10),
            ])
            return ScanReviewValidator.planFindings(board.toTrainingSession()).map(\.kind)
        }

        #expect(ScanReviewValidator.maxPlausibleKilograms == 300)
        #expect(kinds(men: 300).isEmpty)
        #expect(kinds(men: 301) == [.loadTooHeavy(kilograms: 301)])
    }

    @Test(
        "A women's load heavier than the men's load needs a fix",
        arguments: [
            (ScannedLoad(tier: .rx, men: 20, women: 30, unit: .kg), true),
            (ScannedLoad(tier: .rx, men: 45, women: 65, unit: .lb), true),
            (ScannedLoad(tier: .rx, men: 43, women: 30, unit: .kg), false),
            (ScannedLoad(tier: .single, men: 24, women: 24, unit: .kg), false),
            (ScannedLoad(tier: .rx, men: 0, women: 15, unit: .kg), false),
        ]
    )
    func womenHeavierThanMen(load: ScannedLoad, isFlagged: Bool) {
        let board = Self.board([
            Self.wod([ScannedMovement(name: "Thrusters", rawName: "Thrusters", targetValue: 10, loads: [load])], format: .amrap, timeCapMin: 10),
        ])

        let kinds = ScanReviewValidator.planFindings(board.toTrainingSession()).map(\.kind)

        #expect(kinds == (isFlagged ? [.womenHeavierThanMen] : []))
    }

    @Test("Ordinary men/women Rx loads, with a decimal written 22,5, are clean")
    func ordinaryLoadsAreClean() {
        let pairs: [(String, Double, Double)] = [("Thrusters", 43, 30), ("Dumbbell Snatch", 22.5, 15), ("Kettlebell Swing", 24, 16)]
        let movements = pairs.map { name, men, women in
            ScannedMovement(
                name: name,
                rawName: name,
                targetValue: 12,
                loads: [ScannedLoad(tier: .rx, men: men, women: women, unit: .kg)]
            )
        }
        let board = Self.board([Self.wod(movements, format: .amrap, timeCapMin: 12)])

        #expect(ScanReviewValidator.planFindings(board.toTrainingSession()).isEmpty)
    }

    // MARK: - Unit families: clean readings

    @Test(
        "A correctly read men/women split in any unit family produces no finding and no weight",
        arguments: [
            ("Cal Row", 15.0, 12.0, ScannedTargetUnit.calories, ExerciseTarget.calories(15)),
            ("Run", 400.0, 200.0, .meters, .meters(400)),
            ("Plank", 60.0, 45.0, .seconds, .seconds(60)),
            ("Plank", 45.0, 45.0, .seconds, .seconds(45)),
            ("Cal Row", 12.0, 12.0, .calories, .calories(12)),
            ("Burpees", 20.0, 15.0, .reps, .reps(20)),
            ("Box Jumps", 15.0, 12.0, .reps, .reps(15)),
        ]
    )
    func cleanSplitProducesNothing(name: String, men: Double, women: Double, unit: ScannedTargetUnit, expected: ExerciseTarget) throws {
        let board = Self.board([
            Self.wod(
                [ScannedMovement(name: name, rawName: "\(name) \(Int(men))/\(Int(women))", targetValue: men, targetUnit: unit, targetValueWomen: women)],
                format: .amrap,
                timeCapMin: 10
            ),
        ])
        let plan = board.toTrainingSession()
        let exercise = try #require(plan.workouts.first?.exercises.first)

        #expect(exercise.target == expected)
        #expect(exercise.weight == nil)
        #expect(ScanReviewValidator.planFindings(plan).isEmpty)
        #expect(ScanReviewValidator.hardFindings(board: board, plan: plan).isEmpty)
        #expect(ScanReviewValidator.boardFindings(board: board, fixes: [], plan: plan).isEmpty)
    }

    @Test("A calorie split keeps the women's number on the movement")
    func calorieSplitKeepsWomenNumber() throws {
        let board = Self.board([Self.wod([Self.splitMovement("Cal Row", 15, 12, .calories)], format: .amrap, timeCapMin: 10)])
        let exercise = try #require(board.toTrainingSession().workouts.first?.exercises.first)

        #expect(exercise.target == .calories(15))
        #expect(exercise.info?.contains("12") == true)
    }

    // MARK: - Unit families: misreadings must be caught

    @Test(
        "A cardio or hold movement read as reps is caught",
        arguments: [
            ("Cal Row", 15.0, 12.0),
            ("Run", 400.0, 200.0),
            ("Plank", 60.0, 45.0),
        ]
    )
    func cardioReadAsRepsIsCaught(name: String, men: Double, women: Double) {
        let board = Self.board([Self.wod([Self.splitMovement(name, men, women, .reps)], format: .amrap, timeCapMin: 10)])

        let findings = ScanReviewValidator.planFindings(board.toTrainingSession())

        withKnownIssue("M-A9: the validator has no unit-versus-movement rule, a cardio movement counted in reps passes silently") {
            #expect(!findings.isEmpty)
        }
    }

    @Test(
        "A cardio, hold or height movement read as a kilogram load is caught",
        arguments: [
            ("Cal Row", 15.0, 12.0),
            ("Run", 200.0, 100.0),
            ("Plank", 60.0, 45.0),
            ("Box Jumps", 24.0, 20.0),
        ]
    )
    func cardioReadAsKilogramsIsCaught(name: String, men: Double, women: Double) {
        let load = ScannedLoad(tier: .rx, men: men, women: women, unit: .kg)
        let board = Self.board([
            Self.wod([ScannedMovement(name: name, rawName: name, targetValue: 12, loads: [load])], format: .amrap, timeCapMin: 10),
        ])
        let plan = board.toTrainingSession()

        let findings = ScanReviewValidator.planFindings(plan)

        withKnownIssue("M-A9: kilograms on a cardio, hold or box-height movement pass silently when they look plausible") {
            #expect(!findings.isEmpty)
        }
    }

    @Test("A cardio movement read as a set load in kilograms is caught")
    func cardioSetLoadIsCaught() {
        let sets = [ScannedSet(value: 15, unit: .reps, load: 12, loadUnit: .kg)]
        let board = Self.board([
            Self.strength("Cal Row", movements: [ScannedMovement(name: "Cal Row", rawName: "Cal Row", sets: sets)]),
        ])

        let findings = ScanReviewValidator.planFindings(board.toTrainingSession())

        withKnownIssue("M-A9: a kilogram set load on a rowing movement passes silently") {
            #expect(!findings.isEmpty)
        }
    }

    // MARK: - Side blocks

    @Test(
        "A warm-up or cool-down block with no cap and an unknown movement is checked like any block",
        arguments: [ScannedSectionKind.warmup, .cooldown]
    )
    func sideBlockFindings(kind: ScannedSectionKind) throws {
        let side = ScannedSection(
            kind: kind,
            format: .amrap,
            movements: [ScannedMovement(name: "flibbertigibbet", rawName: "Mystery drill", targetValue: 10)]
        )
        let board = Self.board([
            Self.strength("Back Squat", movements: [Self.movement("Back Squat", reps: 5)]),
            side,
        ])
        let plan = board.toTrainingSession()
        let block = try #require(kind == .warmup ? plan.warmUp?.block : plan.coolDown?.block)
        let all = ScanReviewValidator.boardFindings(board: board, fixes: [], plan: plan) + ScanReviewValidator.planFindings(plan)

        #expect(block.timeCap == 15)
        withKnownIssue("M-C2: side blocks never reach the validator, so the default cap goes unreported") {
            #expect(all.contains { $0.kind == .defaultTimeCapApplied(minutes: 15) && $0.blockId == block.id })
        }
        withKnownIssue("M-C2: side blocks never reach the validator, so an unknown movement goes unreported") {
            #expect(all.contains { $0.kind == .unknownMovement(rawName: "Mystery drill") && $0.blockId == block.id })
        }
    }

    // MARK: - Recompute after edit

    @Test("Plan findings close on their own once an edit makes the rule pass")
    func planFindingsRecomputeAfterEdit() throws {
        let heavy = ScannedLoad(tier: .rx, men: 350, women: 0, unit: .kg)
        let board = Self.board([
            Self.wod([ScannedMovement(name: "Thrusters", rawName: "Thrusters", targetValue: 10, loads: [heavy])], format: .forTime, timeCapMin: 0),
        ])
        let plan = board.toTrainingSession()
        let before = ScanReviewValidator.planFindings(plan)
        #expect(Set(before.map(\.kind.severity)) == [.needsFix, .needsConfirmation])

        let block = plan.workouts[0]
        var exerciseDraft = ExerciseSessionDraft(exercise: block.exercises[0])
        exerciseDraft.weight = WeightConfiguration(men: 43, women: 30)
        var blockDraft = WorkoutSessionDraft(workout: block)
        blockDraft.timeCap = 8
        blockDraft.exercises = [ExerciseSession(id: block.exercises[0].id, draft: exerciseDraft)]
        let edited = Self.plan(plan, replacing: WorkoutSessionNew(id: block.id, draft: blockDraft))

        #expect(ScanReviewValidator.planFindings(edited).isEmpty)
    }

    @Test("A recomputed finding carries a confirmation over by block, movement and kind")
    func recomputedFindingCarriesConfirmation() throws {
        let board = Self.board([
            Self.wod([ScannedMovement(name: "flibbertigibbet", rawName: "Flibber", targetValue: 10)], format: .amrap, timeCapMin: 10),
        ])
        let plan = board.toTrainingSession()
        var confirmed = try #require(ScanReviewValidator.planFindings(plan).first)
        confirmed.isConfirmed = true

        let block = plan.workouts[0]
        var blockDraft = WorkoutSessionDraft(workout: block)
        blockDraft.timeCap = 20
        let edited = Self.plan(plan, replacing: WorkoutSessionNew(id: block.id, draft: blockDraft))
        let after = try #require(ScanReviewValidator.planFindings(edited).first)

        #expect(after.isSameIssue(as: confirmed))
        #expect(after.id != confirmed.id)
    }

    @Test("A confirmation survives the chat Apply, which rebuilds the plan with new block and exercise ids")
    func confirmationSurvivesRegeneratedIds() throws {
        let board = Self.board([
            Self.wod([ScannedMovement(name: "flibbertigibbet", rawName: "Flibber", targetValue: 10)], format: .amrap, timeCapMin: 10),
        ])
        var confirmed = try #require(ScanReviewValidator.planFindings(board.toTrainingSession()).first)
        confirmed.isConfirmed = true

        let rebuilt = try #require(ScanReviewValidator.planFindings(board.toTrainingSession()).first)

        withKnownIssue("M-C5: isSameIssue compares block and exercise ids, which a rebuilt plan regenerates") {
            #expect(rebuilt.isSameIssue(as: confirmed))
        }
    }

    @Test("One bad block in a three-block day gets exactly one finding, on its own block")
    func oneBadBlockIsFlaggedOnItsOwnBlock() throws {
        let board = Self.board([
            Self.wod([Self.movement("Thrusters", reps: 10)], timeCapMin: 10, name: "WOD 1"),
            Self.wod([ScannedMovement(name: "flibbertigibbet", rawName: "Flibber", targetValue: 10)], timeCapMin: 10, name: "WOD 2"),
            Self.wod([Self.movement("Burpees", reps: 10)], timeCapMin: 10, name: "WOD 3"),
        ])
        let plan = board.toTrainingSession()

        let findings = ScanReviewValidator.planFindings(plan)

        #expect(findings.count == 1)
        #expect(findings.first?.blockId == plan.workouts[1].id)
    }

    // MARK: - Severity and open state

    @Test(
        "Severity follows from the kind",
        arguments: [
            (ScanFindingKind.emptyPlan, ScanFindingSeverity.hard),
            (.emptyBlock, .hard),
            (.emomCapNotMultiple(everySeconds: 90), .needsFix),
            (.loadTooHeavy(kilograms: 350), .needsFix),
            (.womenHeavierThanMen, .needsFix),
            (.defaultTimeCapApplied(minutes: 15), .needsConfirmation),
            (.forTimeWithoutCap, .needsConfirmation),
            (.uncertainField(field: "timeCapMin"), .needsConfirmation),
            (.unknownMovement(rawName: "GHD"), .needsConfirmation),
            (.ladderAndRoundsBothSet, .info),
            (.duplicateBlockName, .info),
        ]
    )
    func severityFollowsKind(kind: ScanFindingKind, expected: ScanFindingSeverity) {
        #expect(kind.severity == expected)
        #expect(ScanFinding(kind: kind, blockId: nil, blockName: "Block").severity == expected)
    }

    @Test("Hard and needsFix findings stay open, a confirmation closes only needsConfirmation, info never blocks")
    func openStateBySeverity() {
        func finding(_ kind: ScanFindingKind, confirmed: Bool) -> ScanFinding {
            ScanFinding(kind: kind, blockId: nil, blockName: "Block", isConfirmed: confirmed)
        }

        #expect(finding(.emptyBlock, confirmed: false).isOpen)
        #expect(finding(.emptyBlock, confirmed: true).isOpen)
        #expect(finding(.loadTooHeavy(kilograms: 400), confirmed: true).isOpen)
        #expect(finding(.forTimeWithoutCap, confirmed: false).isOpen)
        #expect(!finding(.forTimeWithoutCap, confirmed: true).isOpen)
        #expect(!finding(.duplicateBlockName, confirmed: false).isOpen)
    }

    // MARK: - Builders

    /// Board around the given sections; the title is fixed so plan-level findings have a stable name.
    private static func board(_ sections: [ScannedSection], kind: ScannedBoardKind = .wodDay) -> ScannedBoard {
        ScannedBoard(boardKind: kind, title: "Friday", activity: "crossTraining", sections: sections)
    }

    /// Timed conditioning block; `uncertain` is the model's list of doubtful fields.
    private static func wod(
        _ movements: [ScannedMovement],
        format: ScannedSectionFormat = .amrap,
        timeCapMin: Double = 0,
        name: String = "WOD",
        everySec: Int = 0,
        repScheme: [Int] = [],
        roundCount: Int = 0,
        uncertain: [String] = []
    ) -> ScannedSection {
        ScannedSection(
            kind: .conditioning,
            name: name,
            format: format,
            timeCapMin: timeCapMin,
            everySec: everySec,
            roundCount: roundCount,
            repScheme: repScheme,
            uncertain: uncertain,
            movements: movements
        )
    }

    /// Untimed set work.
    private static func strength(_ name: String, movements: [ScannedMovement]) -> ScannedSection {
        ScannedSection(kind: .strength, name: name, movements: movements)
    }

    /// Single-target movement counted in reps.
    private static func movement(_ name: String, reps: Double) -> ScannedMovement {
        ScannedMovement(name: name, rawName: name, targetValue: reps)
    }

    /// Movement with a men/women split in one unit.
    private static func splitMovement(_ name: String, _ men: Double, _ women: Double, _ unit: ScannedTargetUnit) -> ScannedMovement {
        ScannedMovement(name: name, rawName: "\(name) \(Int(men))/\(Int(women))", targetValue: men, targetUnit: unit, targetValueWomen: women)
    }

    /// Same plan with one block swapped, as the editor does after a save.
    private static func plan(_ plan: TrainingSession, replacing block: WorkoutSessionNew) -> TrainingSession {
        TrainingSession(
            id: plan.id,
            date: plan.date,
            title: plan.title,
            activity: plan.activity,
            location: plan.location,
            warmUp: plan.warmUp,
            workouts: plan.workouts.map { $0.id == block.id ? block : $0 },
            coolDown: plan.coolDown
        )
    }
}
