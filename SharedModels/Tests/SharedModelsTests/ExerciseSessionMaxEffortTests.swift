//
//  ExerciseSessionMaxEffortTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba
//

import Foundation
import Testing

@testable import SharedModels

/// The unit of a "max" exercise: how it is resolved, stored, edited and carried from plan to plan.
@Suite("Exercise session max effort")
struct ExerciseSessionMaxEffortTests {

    // MARK: - Resolution

    /// A max rower with a stored unit wins over the movement's usual one.
    @Test("A stored unit wins over the movement's usual one")
    func storedUnitWins() {
        let session = Self.session(type: .rowing, maxEffortUnit: .meters)

        #expect(session.maxEffortCountUnit == .meters)
    }

    /// Machines count calories when the plan stored nothing.
    @Test(
        "A machine with no stored unit counts calories",
        arguments: [ExerciseType.rowing, .skiErg, .assaultBike, .cycling, .anyMachine]
    )
    func machineFallsBackToCalories(type: ExerciseType) {
        #expect(type.defaultMaxEffortUnit == .calories)
        #expect(Self.session(type: type).maxEffortCountUnit == .calories)
    }

    /// Bodyweight and barbell work have no machine unit.
    @Test("A repetition movement counts no machine unit", arguments: [ExerciseType.pullUps, .backSquat, .deadlift])
    func repetitionMovementCountsNoUnit(type: ExerciseType) {
        #expect(type.defaultMaxEffortUnit == .reps)
        #expect(Self.session(type: type).maxEffortCountUnit == nil)
    }

    /// Reps are the bare default, so a stored reps unit asks for no machine total.
    @Test("A stored reps unit gives no machine unit")
    func storedRepsGivesNoUnit() {
        #expect(Self.session(type: .rowing, maxEffortUnit: .reps).maxEffortCountUnit == nil)
    }

    /// A prescribed amount is a target, not a max.
    @Test("An exercise with a target is not asked for a max total")
    func targetBlocksTheMaxUnit() {
        let session = Self.session(type: .rowing, target: .calories(20), maxEffortUnit: .calories)

        #expect(session.maxEffortCountUnit == nil)
    }

    /// The flag decides: a leftover unit on a normal exercise must not turn it into a max.
    @Test("An exercise that is not max is not asked for a max total")
    func notMaxGivesNoUnit() {
        let session = Self.session(type: .rowing, isMaxEffort: false, maxEffortUnit: .calories)

        #expect(session.maxEffortCountUnit == nil)
    }

    // MARK: - Storage

    /// The unit written into the plan comes back unchanged.
    @Test("The unit survives an encode and decode round trip")
    func unitRoundTrips() throws {
        let session = Self.session(type: .rowing, maxEffortUnit: .calories)
        let decoded = try JSONDecoder().decode(ExerciseSession.self, from: JSONEncoder().encode(session))

        #expect(decoded == session)
        #expect(decoded.maxEffortUnit == .calories)
    }

    /// Plans saved before the unit existed lack the key and must still open as a max with no unit.
    @Test("A plan saved without the unit key decodes with no unit")
    func oldPlanDecodesWithoutUnit() throws {
        let session = Self.session(type: .rowing, maxEffortUnit: .calories)
        let data = try Self.json(of: session, without: "maxEffortUnit")
        let decoded = try JSONDecoder().decode(ExerciseSession.self, from: data)

        #expect(decoded.isMaxEffort)
        #expect(decoded.maxEffortUnit == nil)
        #expect(decoded.maxEffortCountUnit == .calories)
    }

    // MARK: - Editing and copying

    /// Opening "Edit Exercise" and saving without a change must not lose the unit.
    @Test("The exercise editor's draft carries the unit both ways")
    func draftRoundTripKeepsTheUnit() {
        let session = Self.session(type: .rowing, maxEffortUnit: .meters)
        let draft = ExerciseSessionDraft(exercise: session)
        let saved = ExerciseSession(id: session.id, draft: draft)

        #expect(draft.maxEffortUnit == .meters)
        #expect(draft.isMaxEffort)
        #expect(saved == session)
    }

    /// Importing a shared plan makes a copy, which must keep what each "max" counts.
    @Test("A plan imported as a copy keeps the unit")
    func importedCopyKeepsTheUnit() throws {
        let movement = ScannedMovement(name: "Row", targetUnit: .calories, maxEffort: true)
        let plan = try Self.plan(of: movement)
        let copy = plan.withNewIdentity(id: UUID(), date: Date(timeIntervalSince1970: 0))

        let exercise = try #require(copy.workouts.first?.exercises.first)
        #expect(exercise.isMaxEffort)
        #expect(exercise.maxEffortUnit == .calories)
    }

    /// The catalog repair pass rebuilds exercises and must not drop the unit on the way.
    @Test("Re-matching an unknown exercise against the catalog keeps the unit")
    func catalogRematchKeepsTheUnit() throws {
        let unknown = ExerciseSession(
            type: .unknown,
            customName: "Row",
            target: nil,
            weight: nil,
            info: nil,
            isMaxEffort: true,
            maxEffortUnit: .calories
        )
        let rematched = try #require(unknown.rematchedAgainstCatalog())

        #expect(rematched.type == .rowing)
        #expect(rematched.isMaxEffort)
        #expect(rematched.maxEffortUnit == .calories)
    }

    // MARK: - Helpers

    /// A session with only the fields these tests vary; a max exercise with no target by default.
    private static func session(
        type: ExerciseType,
        target: ExerciseTarget? = nil,
        isMaxEffort: Bool = true,
        maxEffortUnit: SetUnit? = nil
    ) -> ExerciseSession {
        ExerciseSession(
            type: type,
            target: target,
            weight: nil,
            info: nil,
            isMaxEffort: isMaxEffort,
            maxEffortUnit: maxEffortUnit
        )
    }

    /// The session as JSON with one key removed, the way an older build saved it.
    private static func json(of session: ExerciseSession, without key: String) throws -> Data {
        let encoded = try JSONEncoder().encode(session)
        let parsed = try JSONSerialization.jsonObject(with: encoded) as? [String: Any]
        var object = try #require(parsed)
        object.removeValue(forKey: key)
        return try JSONSerialization.data(withJSONObject: object)
    }

    /// A one-block plan built from the scan of this single movement.
    private static func plan(of movement: ScannedMovement) throws -> TrainingSession {
        let section = ScannedBoardBuilders.section(kind: .conditioning, format: .maxEffort, movements: [movement])
        let board = ScannedBoard(boardKind: .wodDay, title: "Test board", activity: "crossTraining", sections: [section])
        return board.toTrainingSession(scanDate: Date(timeIntervalSince1970: 0))
    }
}
