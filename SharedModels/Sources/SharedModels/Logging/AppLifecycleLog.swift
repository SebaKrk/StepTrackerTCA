//
//  AppLifecycleLog.swift
//  SharedModels
//
//  Created by Sebastian Ściuba
//

#if os(iOS)
import Foundation
import UIKit

/// Reports when the app goes to the background, the device locks or the system throttles it.
public enum AppLifecycleLog {

    /// Observes for the rest of the app's life and sends one line per change to `write`; call once at launch.
    @MainActor
    public static func start(write: @escaping @Sendable (String) -> Void) {
        let center = NotificationCenter.default

        /// Registers one observer that sends `message()` to `write` whenever `name` is posted.
        func observe(_ name: Notification.Name, _ message: @escaping @Sendable () -> String) {
            _ = center.addObserver(forName: name, object: nil, queue: nil) { _ in
                write(message())
            }
        }

        observe(UIApplication.willResignActiveNotification) { "[Lifecycle] app inactive" }
        observe(UIApplication.didBecomeActiveNotification) { "[Lifecycle] app active" }
        observe(UIApplication.didEnterBackgroundNotification) { "[Lifecycle] app in background" }
        observe(UIApplication.willEnterForegroundNotification) { "[Lifecycle] app returning to foreground" }
        observe(UIApplication.protectedDataWillBecomeUnavailableNotification) { "[Lifecycle] device locking — protected data unavailable" }
        observe(UIApplication.protectedDataDidBecomeAvailableNotification) { "[Lifecycle] device unlocked — protected data available" }
        observe(UIApplication.didReceiveMemoryWarningNotification) { "[Lifecycle] memory warning" }
        observe(ProcessInfo.thermalStateDidChangeNotification) {
            "[Lifecycle] thermal state \(AppLifecycleLog.thermalName(ProcessInfo.processInfo.thermalState))"
        }
        observe(Notification.Name.NSProcessInfoPowerStateDidChange) {
            "[Lifecycle] low power mode \(ProcessInfo.processInfo.isLowPowerModeEnabled)"
        }
    }

    /// Readable name of a thermal state for a log line.
    private static func thermalName(_ state: ProcessInfo.ThermalState) -> String {
        switch state {
        case .nominal: return "nominal"
        case .fair: return "fair"
        case .serious: return "serious"
        case .critical: return "critical"
        @unknown default: return "unknown"
        }
    }
}
#endif
