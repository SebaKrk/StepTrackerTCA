//
//  AppVersion.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 17/12/2026.
//

import Foundation

/// The version of the running app, as shown to the user.
enum AppVersion {

    /// Marketing version with the build in brackets, e.g. "1.0 (12)".
    static func display(bundle: Bundle = .main) -> String {
        let version = bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "-"
        let build = bundle.infoDictionary?["CFBundleVersion"] as? String ?? "-"
        return "\(version) (\(build))"
    }
}
