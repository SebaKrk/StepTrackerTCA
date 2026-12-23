//
//  DeviceOption+StorageKey.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 22/12/2026.
//

import Foundation

extension DeviceOption {

    /// Stable persistence identifier; do not rename existing values, they are stored in UserDefaults.
    public var storageKey: String {
        switch self {
        case .watch:   return "watch"
        case .hrBelt:  return "hrBelt"
        case .iphone:  return "iphone"
        case .airPods: return "airPods"
        case .mirror:  return "mirror"
        }
    }

    /// Restores a pickable option from `storageKey`; returns `nil` for unknown keys and `mirror`.
    public init?(storageKey: String) {
        switch storageKey {
        case "watch":   self = .watch
        case "hrBelt":  self = .hrBelt
        case "iphone":  self = .iphone
        case "airPods": self = .airPods
        default:        return nil
        }
    }

}
