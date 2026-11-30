//
//  HKWorkoutSessionDelegate.swift
//  MyFitnessJournal Watch App
//
//  Created by Sebastian Sciuba on 31/05/2025.
//

import Foundation
import HealthKit
import OSLog
import SharedModels
import os

// MARK: - HKWorkoutSessionDelegate (Both Platforms)
extension DefaultTrainingManager: HKWorkoutSessionDelegate {
    
    public func workoutSession(_ workoutSession: HKWorkoutSession,
                               didChangeTo toState: HKWorkoutSessionState,
                               from fromState: HKWorkoutSessionState,
                               date: Date) {
        guard isCurrentSession(workoutSession, callback: "didChangeTo \(toState.rawValue)") else { return }

        Logger.trainingManager.info("sessionState \(fromState.rawValue) → \(toState.rawValue)")
        
        Task { @MainActor in
            self.workoutSessionIsRunning = toState == .running
            self.workoutSessionContinuation?.yield(self.workoutSessionIsRunning)
            self.workoutSessionStateContinuation?.yield(toState)

#if os(watchOS)
            // watchOS: Send elapsed time to iOS
            await sendElapsedTimeToCompanion(date: date)
#endif
        }
        
        // Handle workout end using the method from TrainingSessionStateControl
        if toState == .ended {
            handleWorkoutEnd(date: date)
        }
    }
    
    public func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        guard isCurrentSession(workoutSession, callback: "didFailWithError") else { return }
        Logger.trainingManager.error("workoutSession failed: \(error.localizedDescription)")
        let nsError = error as NSError
        let state = workoutSession.state.description
        Task {
            await WorkoutFileLogger.shared.log("[Delegate] FAILED — domain=\(nsError.domain), code=\(nsError.code), state=\(state), error=\(nsError.localizedDescription)")
        }
    }
    
    // MARK: - iOS-specific Delegate Methods

#if os(iOS)
    /// Watch payloads that could not be processed since launch; only the first and every 50th is logged.
    fileprivate static let failedWatchPayloads = OSAllocatedUnfairLock(initialState: 0)

    /// iOS-specific: Handle data received from Apple Watch
    public func workoutSession(_ workoutSession: HKWorkoutSession,
                               didReceiveDataFromRemoteWorkoutSession data: [Data]) {
        guard isCurrentSession(workoutSession, callback: "didReceiveData") else { return }
        let callbackAt = Date()
        let totalBytes = data.reduce(0) { $0 + $1.count }
        Logger.trainingManager.info("didReceiveDataFromRemoteWorkoutSession — \(data.count) object(s), \(totalBytes) bytes")
        HeartRateTrace.record(stage: "rx batch", at: callbackAt, detail: "\(data.count) object(s), \(totalBytes) B")

        Task { @MainActor in
            do {
                for dataElement in data {
                    try processReceivedWatchData(dataElement, receivedAt: callbackAt)
                }
            } catch {
                Logger.trainingManager.error("processReceivedWatchData failed: \(error.localizedDescription)")
                let failures = DefaultTrainingManager.failedWatchPayloads.withLock { count -> Int in
                    count += 1
                    return count
                }
                // The first failure, then every 50th, so a Watch on an older build cannot flood the file.
                if failures == 1 || failures % 50 == 0 {
                    let reason = error.localizedDescription
                    Task { await WorkoutFileLogger.shared.log("[Mirror] processing a Watch payload batch FAILED (\(failures) batch(es) so far, \(totalBytes) B in this one): \(reason)") }
                }
            }
        }
    }

    /// iOS-specific: Handle disconnection from Apple Watch
    public func workoutSession(_ workoutSession: HKWorkoutSession,
                               didDisconnectFromRemoteDeviceWithError error: Error?) {
        guard isCurrentSession(workoutSession, callback: "didDisconnect") else { return }
        let state = workoutSession.state.description
        let errorDescription = error?.localizedDescription ?? "no error"
        Logger.trainingManager.notice("disconnected from Watch: \(errorDescription), state=\(state)")
        Task {
            await WorkoutFileLogger.shared.log("[Disconnect] mirrored session — state=\(state), error=\(errorDescription)")
        }

        Task { @MainActor in
            // Disconnect ≠ stopped (IOS-00098-G). The old `.stopped` yield here made the
            // UI fake a workout end while the Watch kept measuring. A dead link is a
            // separate signal — the primary session may still be running and the system
            // auto-reconnects (start handler will deliver a fresh mirrored session).
            //
            // Mirroring also disconnects on a NORMAL end (logs: "state=ended, no error")
            // — that teardown must not raise a connection-lost banner.
            guard workoutSession.state == .running || workoutSession.state == .paused else {
                Logger.trainingManager.info("didDisconnect during teardown (state=\(state)) — not a link loss")
                return
            }
            self.yieldWatchConnectionStatus(.lost)
        }
    }
#endif
    
    // MARK: - Helper Methods

    /// Identity guard against stale-session callbacks.
    ///
    /// After a mirroring reconnect, `workoutSessionMirroringStartHandler` replaces
    /// `self.session` with a fresh instance, but the abandoned one can still fire
    /// delegate callbacks — without this guard they would mutate state belonging
    /// to the new session (e.g. a late `didDisconnect` yielding `.stopped` right
    /// after a successful reconnect).
    private func isCurrentSession(_ workoutSession: HKWorkoutSession, callback: String) -> Bool {
        guard workoutSession === session else {
            Logger.trainingManager.notice("ignoring \(callback) from stale session (state=\(workoutSession.state.rawValue))")
            return false
        }
        return true
    }

#if os(watchOS)
    private func sendElapsedTimeToCompanion(date: Date) async {
        guard let session = self.session else {
            Logger.trainingManager.error("sendElapsedTimeToCompanion — no session")
            return
        }
        let elapsedTimeInterval = session.associatedWorkoutBuilder().elapsedTime(at: date)
        let elapsedTime = WorkoutElapsedTime(timeInterval: elapsedTimeInterval, date: date)
        guard let elapsedTimeData = try? JSONEncoder().encode(elapsedTime) else {
            Logger.trainingManager.error("sendElapsedTimeToCompanion — encode failed")
            return
        }
        await sendData(elapsedTimeData)
    }
#endif
}

// MARK: - Supporting Types
struct WorkoutElapsedTime: Codable {
    var timeInterval: TimeInterval
    var date: Date
}
