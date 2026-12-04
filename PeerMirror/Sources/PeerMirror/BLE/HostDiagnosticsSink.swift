//
//  HostDiagnosticsSink.swift
//  PeerMirror
//
//  Created by Sebastian Ściuba
//

#if !os(watchOS)
import Foundation
import SharedModels
import os

/// Hands the host's BLE diagnostics to the app, which owns the log file the package cannot write to.
public enum HostDiagnosticsSink {

    /// The installed receiver; `nil` until the app installs one.
    private static let installedReceiver = OSAllocatedUnfairLock<HostDiagnosticsReceiver?>(initialState: nil)

    /// Installs the receiver of host diagnostics, called with a line and the time it happened; call once at launch.
    public static func install(_ receiver: @escaping @Sendable (String, Date) -> Void) {
        installedReceiver.withLock { $0 = HostDiagnosticsReceiver(handle: receiver) }
    }

    /// Hands one diagnostic line, tagged `[BLE-Host]`, to the installed receiver; the line is not built when none is installed.
    static func write(_ message: @autoclosure () -> String) {
        deliver { "[BLE-Host] \(message())" }
    }

    /// Hands one heart-rate trace line to the installed receiver, only while verbose logs are on.
    static func trace(_ line: @autoclosure () -> String) {
        guard WorkoutLogStore.isVerboseEnabled else { return }
        deliver(line)
    }

    /// Builds the line and passes it on with the current time, if a receiver is installed.
    private static func deliver(_ line: () -> String) {
        guard let receiver = installedReceiver.withLock({ $0 }) else { return }
        receiver.handle(line(), Date())
    }
}
#endif
