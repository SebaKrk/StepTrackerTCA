//
//  GymRoomDefaultLocation.swift
//  GymRoom
//
//  Created by Sebastian Ściuba
//

import Foundation

/// The keys the box's default class location is stored under.
nonisolated enum GymRoomDefaultLocation {

    /// The key of the address or room name.
    static let nameKey = "gymRoomDefaultLocationName"

    /// The key of the latitude; no value when the address was typed by hand.
    static let latitudeKey = "gymRoomDefaultLocationLatitude"

    /// The key of the longitude; no value when the address was typed by hand.
    static let longitudeKey = "gymRoomDefaultLocationLongitude"
}
