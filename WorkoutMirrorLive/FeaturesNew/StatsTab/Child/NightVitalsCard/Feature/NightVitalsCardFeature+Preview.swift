//
//  NightVitalsCardFeature+Preview.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 21/12/2026.
//

import SharedModels

/// A card state for previews.
extension NightVitalsCardFeature.State {

    /// A state that shows the given content with the Pro lock open.
    static func preview(_ content: NightVitalsCardFeature.Content) -> Self {
        // Previews only: the stored tier decides whether the lock covers the card.
        StoredSubscriptionTier.set(.pro)

        return Self(content: content)
    }
}
