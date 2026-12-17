//
//  WebsitePage.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 17/12/2026.
//

import Foundation

/// A page of the app's website that the app links to.
enum WebsitePage: String, Identifiable, Sendable {

    /// The home page.
    case home

    /// The privacy policy.
    case privacy

    /// The support page.
    case support

    /// Stable identity for presenting the page.
    var id: String { rawValue }

    /// The page's address on the site that belongs to this build, in the language the app runs in.
    func url(bundle: Bundle = .main) -> URL {
        Self.url(
            for: self,
            bundleID: bundle.bundleIdentifier,
            languageCode: bundle.preferredLocalizations.first
        )
    }

    /// Builds the address from plain values so the mapping stays independent of the running app.
    static func url(for page: WebsitePage, bundleID: String?, languageCode: String?) -> URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = host(for: bundleID)
        components.path = "/" + languageFolder(for: languageCode) + fileName(for: page)
        // The components above are constants, so the address always forms.
        return components.url!
    }

    /// The release bundle reads the production site; every other build reads the preview.
    private static func host(for bundleID: String?) -> String {
        switch bundleID {
        case "ss.lf.WorkoutMirrorLive": "myfitnessjournal.app"
        default: "myfitnessjournal-dev.web.app"
        }
    }

    /// Polish lives at the site's root; other languages in their own folder, English as the fallback.
    private static func languageFolder(for languageCode: String?) -> String {
        let code = languageCode.map { String($0.prefix(2)).lowercased() }
        switch code {
        case "pl": return ""
        case "de", "es", "fr", "it": return (code ?? "en") + "/"
        default: return "en/"
        }
    }

    /// The page's clean address on the site; the home page is the folder itself.
    private static func fileName(for page: WebsitePage) -> String {
        switch page {
        case .home: ""
        case .privacy: "privacy"
        case .support: "support"
        }
    }
}
