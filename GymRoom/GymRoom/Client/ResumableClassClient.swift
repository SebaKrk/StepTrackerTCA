//
//  ResumableClassClient.swift
//  GymRoom
//
//  Created by Sebastian Ściuba
//

import ComposableArchitecture
import Foundation

/// TCA dependency boundary over the stored token of the class that is running, so a class restarted
/// after the app died keeps its QR code and the phones that were in it come back without a new scan.
struct ResumableClassClient: Sendable {

    /// The token to start `gymClassId` with: the stored one when the same class was started less than
    /// `ResumableClass.resumeWindow` before `now` and never ended, otherwise a fresh one that is stored.
    var token: @Sendable (_ gymClassId: UUID, _ now: Date) -> UUID

    /// Forgets the stored token; called when the trainer ends the class on purpose.
    var clear: @Sendable () -> Void
}

// MARK: - DependencyValues

extension DependencyValues {

    /// The client that keeps the token of the running class.
    var resumableClassClient: ResumableClassClient {
        get { self[ResumableClassClientKey.self] }
        set { self[ResumableClassClientKey.self] = newValue }
    }
}

// MARK: - DependencyKey

private enum ResumableClassClientKey: DependencyKey {

    /// The key the running class is stored under.
    nonisolated static let storageKey = "gymRoomResumableClass"

    /// The client backed by `UserDefaults`.
    static let liveValue = ResumableClassClient(
        token: { gymClassId, now in
            let defaults = UserDefaults.standard
            if let data = defaults.data(forKey: storageKey),
               let saved = try? JSONDecoder().decode(ResumableClass.self, from: data),
               saved.gymClassId == gymClassId,
               (0..<ResumableClass.resumeWindow).contains(now.timeIntervalSince(saved.startedAt)) {
                return saved.token
            }
            let fresh = ResumableClass(gymClassId: gymClassId, token: UUID(), startedAt: now)
            if let data = try? JSONEncoder().encode(fresh) {
                defaults.set(data, forKey: storageKey)
            }
            return fresh.token
        },
        clear: {
            UserDefaults.standard.removeObject(forKey: storageKey)
        }
    )

    /// A client for tests and previews: a fixed token and nothing stored.
    static let testValue = ResumableClassClient(
        token: { _, _ in UUID(uuidString: "00000000-0000-0000-0000-000000000001")! },
        clear: {}
    )
}
