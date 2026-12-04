//
//  ExerciseLogInputSetColumnsTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba
//

import Foundation
import Testing

@testable import SharedModels

/// Which movements get a kg column in their set table: loaded lifts do, bodyweight ones do not.
@Suite("Exercise log input set columns")
struct ExerciseLogInputSetColumnsTests {

    /// Handstand push-ups and pull-ups are counted in reps only.
    @Test(
        "S2, S4 · A bodyweight movement has no kg column",
        arguments: [ExerciseType.handstandPushUps, .pullUps]
    )
    func s2_s4_bodyweightHasNoWeightColumn(type: ExerciseType) {
        #expect(ExerciseLogInput(exerciseType: type).offersWeightInSets == false)
    }

    /// A bar, a dumbbell or a kettlebell is loaded, whatever the plan wrote.
    @Test(
        "S2 · A loaded lift keeps its kg column",
        arguments: [ExerciseType.shoulderPress, .backSquat]
    )
    func s2_loadedLiftKeepsItsWeightColumn(type: ExerciseType) {
        #expect(ExerciseLogInput(exerciseType: type).offersWeightInSets)
    }

    /// A name the catalog does not know must never lose the place to type a load.
    @Test("A movement outside the catalog keeps its kg column")
    func unknownMovementKeepsItsWeightColumn() {
        #expect(ExerciseLogInput(unmatchedName: "Z-press").offersWeightInSets)
    }

    /// The scan stores a movement it could not match as `.unknown`; that is no reason to hide a load.
    @Test("A movement stored as unknown keeps its kg column")
    func storedUnknownKeepsItsWeightColumn() {
        #expect(ExerciseLogInput(exerciseType: .unknown).offersWeightInSets)
    }

    /// The athlete's own "no equipment" choice removes the load even from a lift.
    @Test("Choosing no equipment drops the kg column")
    func noEquipmentDropsTheWeightColumn() {
        let input = ExerciseLogInput(exerciseType: .shoulderPress, equipmentSelection: ExerciseEquipmentSelection.none)

        #expect(input.offersWeightInSets == false)
    }

    @Test("S6 · A metres target counts metres in sets")
    func s6_metresTargetCountsMetresInSets() {
        #expect(ExerciseLogInput(exerciseType: .running, category: .cardio, target: .meters(200)).setsCountMeters)
        #expect(!ExerciseLogInput(exerciseType: .pullUps, category: .gymnastics, target: .reps(15)).setsCountMeters)
    }

    @Test("S6 · A set saved before metres existed still decodes")
    func s6_setSavedBeforeMetersExistedStillDecodes() throws {
        let json = #"{"id":"6F9619FF-8B86-D011-B42D-00C04FC964FF","reps":5,"weight":60}"#
        let set = try JSONDecoder().decode(SetEntry.self, from: Data(json.utf8))

        #expect(set.reps == 5)
        #expect(set.meters == nil)
    }
}
