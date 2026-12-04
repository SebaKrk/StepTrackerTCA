//
//  JoinCode.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import Foundation

/// The short code a device without a camera types to join a class, derived from the class token.
public enum JoinCode {

    /// Number of digits in a join code.
    public static let length = 4

    /// Token sent by a device that joins with a code; it never equals a real class token.
    public static let placeholderToken = UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0))

    /// Returns the digits the host shows for the class with this token.
    public static func code(for token: UUID) -> String {
        let bytes = token.uuid
        let value = UInt32(bytes.0) << 24 | UInt32(bytes.1) << 16 | UInt32(bytes.2) << 8 | UInt32(bytes.3)
        let digits = String(value % 10_000)
        return String(repeating: "0", count: length - digits.count) + digits
    }

    /// Whether a payload may join the class with this token: by the token itself or by its code.
    public static func admits(_ payload: HRSamplePayload, classToken: UUID) -> Bool {
        if payload.sessionToken == classToken { return true }
        guard let joinCode = payload.joinCode else { return false }
        return joinCode == code(for: classToken)
    }
}
