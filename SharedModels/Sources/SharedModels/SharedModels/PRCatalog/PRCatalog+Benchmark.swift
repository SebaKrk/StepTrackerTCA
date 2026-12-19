//
//  PRCatalog+Benchmark.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 19/12/2026.
//

import Foundation

extension PRCatalog {

    /// Words that turn a benchmark into a shorter or shared workout, which never ranks against the full one.
    private static let variantWords: Set<String> = ["half", "mini", "partner", "team", "prep", "relay"]

    /// Benchmark whose alias appears as whole words in `text` ("Grace", "WOD 1 - Grace"); nil when none does or the text names a variant ("Half Murph").
    public static func benchmark(named text: String) -> PRMovement? {
        let textTokens = tokens(of: text)
        guard !textTokens.isEmpty, !textTokens.contains(where: variantWords.contains) else { return nil }
        return movements.first { movement in
            movement.category == .benchmarks && movement.wodAliases.contains { alias in
                containsRun(tokens(of: alias), in: textTokens)
            }
        }
    }

    /// Lowercased alphanumeric words of a text, so "Gracefully" never matches "grace".
    private static func tokens(of text: String) -> [String] {
        text.lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
    }

    /// Whether `run` appears as a contiguous slice of `tokens`.
    private static func containsRun(_ run: [String], in tokens: [String]) -> Bool {
        guard !run.isEmpty, tokens.count >= run.count else { return false }
        return (0...(tokens.count - run.count)).contains { start in
            Array(tokens[start..<(start + run.count)]) == run
        }
    }
}
