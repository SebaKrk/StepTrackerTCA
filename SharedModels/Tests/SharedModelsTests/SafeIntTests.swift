//
//  SafeIntTests.swift
//  SharedModelsTests
//
//  Created by Sebastian Ściuba on 28/11/2026.
//

import Testing

@testable import SharedModels

/// `Double.safeInt` is the only conversion the scan mapper may use on a scanned number.
@Suite("Double safeInt")
struct SafeIntTests {

    @Test(
        "Normal values round, extreme values clamp, NaN is zero",
        arguments: [
            (0.0, 0), (21.0, 21), (7.4, 7), (7.5, 8), (-3.6, -4), (400.0, 400), (1_000_000.0, 1_000_000),
            (1e20, 1_000_000), (-1e20, -1_000_000), (Double.infinity, 1_000_000), (-Double.infinity, -1_000_000),
            (Double.nan, 0),
        ]
    )
    func safeIntClampsAndRounds(value: Double, expected: Int) {
        #expect(value.safeInt == expected)
    }
}
