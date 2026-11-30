//
//  WatchAppDelegate.swift
//  WorkoutMirror Watch App
//

import ComposableArchitecture
import HealthKit
import OSLog
import SharedModels
import WatchKit

/// `WKApplicationDelegate` that handles HealthKit workout configuration
/// forwarded from the paired iPhone via `HKHealthStore.startWatchApp(toHandle:)`.
///
/// When iPhone calls `startWatchApp(toHandle:)`, watchOS delivers the workout
/// configuration here **before** the SwiftUI scene is fully rendered. Yielding
/// the activity type to `WorkoutConfigurationStream` allows `AppFeatureAW` to
/// react and start `HRMirrorFeature` — which in turn calls
/// `startMirroringToCompanionDevice()`, automatically bringing the app to the
/// foreground.
///
/// It also writes the app's lifecycle events to the workout log.
final class WatchAppDelegate: NSObject, WKApplicationDelegate {

    @Dependency(\.watchWorkoutSessionClient) private var watchWorkoutSessionClient

    func handle(_ workoutConfiguration: HKWorkoutConfiguration) {
        Logger.appAW.info("[WatchAppDelegate] handle(_:) — activityType: \(workoutConfiguration.activityType.rawValue), locationType: \(workoutConfiguration.locationType.rawValue)")
        WorkoutConfigurationStream.shared.yield(
            .init(
                activityType: workoutConfiguration.activityType,
                locationType: workoutConfiguration.locationType
            )
        )
    }

    /// Called when the system relaunches the app after a crash during an active
    /// `HKWorkoutSession`. May fire in the background, before any scene renders,
    /// so recovery cannot wait for the reducer's launch check — it runs here directly.
    /// `recoverStuckSession` is single-flight, so overlapping with that check is safe.
    func handleActiveWorkoutRecovery() {
        Logger.appAW.notice("[WatchAppDelegate] handleActiveWorkoutRecovery — relaunched after crash mid-workout")
        logLifecycle("system relaunched the app to recover a workout")
        Task { [watchWorkoutSessionClient] in
            _ = await watchWorkoutSessionClient.recoverStuckSession()
        }
    }

    /// The system made the app active.
    func applicationDidBecomeActive() { logLifecycle("app active") }

    /// The system is about to make the app inactive.
    func applicationWillResignActive() { logLifecycle("app inactive") }

    /// The app left the screen.
    func applicationDidEnterBackground() { logLifecycle("app in background") }

    /// The app is about to return to the screen.
    func applicationWillEnterForeground() { logLifecycle("app returning to foreground") }

    /// Writes one lifecycle line stamped with the time of the callback, without making it wait for the file.
    private func logLifecycle(_ text: String) {
        let date = Date()
        Task { await WorkoutFileLogger.shared.log("[Lifecycle] \(text)", at: date) }
    }
}
