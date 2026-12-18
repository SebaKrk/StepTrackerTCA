//
//  TeamDisplayName.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 25/10/2026.
//

import Foundation

/// Name other group members see.
public enum TeamDisplayName {

    /// The nickname, or a stable "Athlete-XXX" from the account id; the first name stays on the device.
    public static func make(nickname: String?, uid: String) -> String {
        if let nickname, !nickname.isEmpty {
            return nickname
        }
        return "Athlete-" + uid.prefix(3).uppercased()
    }
}
