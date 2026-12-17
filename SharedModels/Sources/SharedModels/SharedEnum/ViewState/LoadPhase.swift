//
//  LoadPhase.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 17/12/2026.
//

import Foundation

/// Where a screen's first load stands. A refresh of loaded content never moves it back.
public enum LoadPhase: Equatable, Sendable {

    /// Nothing has been requested yet.
    case idle

    /// The first load is running and there is no content to show.
    case loading

    /// Content is on screen; a refresh replaces it in place.
    case loaded

    /// The load failed and there is no content to show.
    case failed
}
