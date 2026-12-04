//
//  HostDiagnosticsReceiver.swift
//  PeerMirror
//
//  Created by Sebastian Ściuba
//

#if !os(watchOS)
import Foundation

/// Boxes the receiver of host diagnostics, because a bare function kept in a lock gains a wrapper on every read.
struct HostDiagnosticsReceiver: Sendable {

    /// Takes one diagnostic line and the time it happened.
    let handle: @Sendable (String, Date) -> Void
}
#endif
