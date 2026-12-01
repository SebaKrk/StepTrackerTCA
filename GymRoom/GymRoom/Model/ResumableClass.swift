//
//  ResumableClass.swift
//  GymRoom
//
//  Created by Sebastian Ściuba
//

import Foundation

/// The class a trainer started and has not ended, kept so a restarted app can offer the same session token again.
nonisolated struct ResumableClass: Codable, Sendable {

    /// How long after its start a class can still be resumed with the same token.
    static let resumeWindow: TimeInterval = 3 * 60 * 60

    /// The class template that was started.
    let gymClassId: UUID

    /// The session token the phones were given in the QR code.
    let token: UUID

    /// When the class was first started.
    let startedAt: Date
}
