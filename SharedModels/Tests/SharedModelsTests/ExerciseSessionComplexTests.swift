//
//  ExerciseSessionComplexTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba
//

import Foundation
import Testing

@testable import SharedModels

/// A bar complex is one exercise that carries its movements, and plans saved before it still open.
struct ExerciseSessionComplexTests {

    private let parts: [ExerciseType] = [.powerClean, .frontSquat, .pushPress, .thrusters]

    @Test("A complex keeps its parts through a save and a load")
    func complexRoundTrips() throws {
        let complex = ExerciseSession(
            type: .unknown,
            customName: "bar complex",
            target: .reps(7),
            weight: WeightConfiguration(men: 40, women: 30),
            info: nil,
            complexParts: parts
        )
        let decoded = try JSONDecoder().decode(ExerciseSession.self, from: JSONEncoder().encode(complex))

        #expect(decoded.complexParts == parts)
        #expect(decoded.isComplex)
    }

    @Test("A plan saved before complexes existed reads as an ordinary movement")
    func oldPlanHasNoParts() throws {
        let ordinary = ExerciseSession(type: .backSquat, target: .reps(5), weight: nil, info: nil)
        var object = try #require(
            JSONSerialization.jsonObject(with: JSONEncoder().encode(ordinary)) as? [String: Any]
        )
        object.removeValue(forKey: "complexParts")
        let decoded = try JSONDecoder().decode(ExerciseSession.self, from: JSONSerialization.data(withJSONObject: object))

        #expect(decoded.complexParts == nil)
        #expect(!decoded.isComplex)
    }

    @Test("Editing a complex keeps its parts")
    func draftKeepsParts() {
        let complex = ExerciseSession(type: .unknown, customName: "bar complex", target: .reps(7), weight: nil, info: nil, complexParts: parts)

        #expect(ExerciseSession(draft: ExerciseSessionDraft(exercise: complex)).complexParts == parts)
    }
}
