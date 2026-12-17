//
//  SafariView.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 17/12/2026.
//

import SafariServices
import SwiftUI

/// A web page shown inside the app in the system browser.
struct SafariView: UIViewControllerRepresentable {

    /// The address to open.
    let url: URL

    /// Creates the system browser for the address.
    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    /// The browser keeps its own state; nothing to push after creation.
    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}
