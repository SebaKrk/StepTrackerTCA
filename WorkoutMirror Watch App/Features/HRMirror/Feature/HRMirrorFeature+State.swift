//
//  HRMirrorFeature+State.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Sciuba on 25/03/2026.
//

import ComposableArchitecture
import SharedModels
import Foundation
import HealthKit

extension HRMirrorFeature {

    enum Tab: Int, Hashable {
        case controls = 0
        case hr       = 1
        case music    = 2
    }

    /// Post-save mini-summary lifecycle (IOS-00098-D).
    ///
    /// `presented(nil)` means the workout was saved-attempted but `finishWorkout()`
    /// returned no workout (e.g. save failure) — the view shows a fallback message
    /// instead of metrics.
    enum SummaryPhase: Equatable {
        case hidden
        case presented(WatchWorkoutSummary?)
    }

    @ObservableState
    struct State: Equatable {

        // MARK: - Heart Rate

        /// Most recent heart rate reading from the Watch sensor, in beats per minute.
        ///
        /// Starts at `0` until the first `HKAnchoredObjectQuery` sample arrives.
        var heartRate: Int = 0

        /// Heart rate zone derived from `heartRate` relative to `maxHeartRate`.
        ///
        /// Updated on every `hrReceived` action.
        var heartRateZone: HeartRateZone = .resting

        /// Live effort points counter (Myzone-style) — credits time in HR zones
        /// as sensor samples arrive. The Watch sees every reading, so its totals ride
        /// in each payload and the iPhone merges them; the persisted value is still
        /// frozen on the iPhone at session end, from that merged counter.
        /// Fresh per workout — `AppFeatureAW` creates a new `State` for every session.
        var effortPoints = EffortPointsAccumulator()

        /// Timestamp of the previous `hrReceived` sample — the credited duration
        /// for the current sample is the delta between the two.
        var lastEffortSampleDate: Date?

        /// When the sensor last reported; unlike `lastEffortSampleDate` it survives a resume.
        var lastSensorReadingDate: Date?

        /// `true` while the sensor has been silent too long — the shown value is the last known one.
        var isHeartRateStale: Bool = false

        /// Readings in a row the iPhone did not take.
        var failedPhoneSendCount: Int = 0

        /// Whether the iPhone counts as out of reach; never for a workout started on the Watch, which needs no iPhone.
        var isPhoneUnreachable: Bool { !isStartedOnWatch && failedPhoneSendCount >= 2 }

        // MARK: - Workout Clock

        /// Elapsed workout time in seconds.
        ///
        /// Seeded from iPhone on `.workoutStarted` / `.workoutResumed` events
        /// so the Watch clock stays in sync with the phone even after pauses.
        var elapsedSeconds: TimeInterval

        /// Whether the workout is currently paused.
        ///
        /// When `true`, `elapsedTimeTick` actions are ignored so the counter freezes.
        var isPaused: Bool = false

        // MARK: - Configuration

        /// User's estimated maximum heart rate, used to calculate `heartRateZone`.
        ///
        /// Set to `0` until iPhone sends the value via `workoutStarted` or `maxHRUpdated`.
        var maxHeartRate: Int

        // MARK: - Countdown (synced with iPhone)

        /// `true` while the pre-workout 3-2-1 countdown overlay is showing.
        /// Default `true` so Watch shows the countdown **immediately** on HRMirror appearance,
        /// before iPhone's countdownStart event arrives (avoids briefly flashing the workout
        /// view with stopwatch at 00:00). `.countdownStart` from iPhone restarts the timer
        /// (cancelInFlight) for defensive sync; cleared when local timer hits 0 or
        /// `.countdownFinished` arrives.
        var isCountingDown: Bool = true

        /// Remaining seconds in the 3-2-1 countdown overlay. Decremented every second
        /// by `.countdownTick`. Displayed as a large numeric overlay on the Watch screen.
        var countdownRemaining: Int = 3

        // MARK: - UI

        /// Active tab — defaults to `.hr` so the session view opens first.
        var selectedTab: Tab = .hr

        /// Whether the TabView page indicator dots are visible.
        ///
        /// Set to `true` on appear and on screen tap, then auto-hidden after 3 s.
        var showTabIndicator: Bool = true

        // MARK: - Battery

        /// One-shot: `true` once the ≤5% low-battery warning fired this workout —
        /// the minute-cadence poll must not re-present it after the user taps OK.
        var didShowLowBatteryWarning: Bool = false

        /// Presents the low-battery overlay when battery drops to ≤5% — offers ending
        /// the workout now (guaranteed save) instead of riding it out to a power death.
        var isLowBatteryWarningPresented: Bool = false

        // MARK: - Pause Reminder

        /// `true` when the workout is led from the Watch; `false` when the iPhone leads and the Watch accompanies it.
        var leadsWorkout: Bool = true

        /// `true` when the workout was started on the Watch itself, so no iPhone session may steer it.
        var isStartedOnWatch: Bool = false

        /// Presents the "still training?" overlay: the workout is paused while the heart rate stays up.
        var isPauseReminderPresented: Bool = false

        /// `true` once the wearer answered OK — no more reminders until this pause ends.
        var isPauseReminderMuted: Bool = false

        /// Watches how the heart rate behaves after a pause, to tell a real one from an accident.
        var pauseActivity = PauseActivityDetector()

        /// When the question was last raised with a haptic; spaces the repeats.
        var lastPauseReminderDate: Date?

        // MARK: - Workout Configuration

        /// Activity type of the current workout session.
        ///
        /// Passed from iPhone via `.workoutStarted` and used by
        /// `WatchWorkoutSessionClient` to create the correct `HKWorkoutConfiguration`.
        var activityType: HKWorkoutActivityType

        /// Session location from the iPhone's workout configuration — `.running`
        /// alone cannot tell an outdoor run from a treadmill. `.unknown` (the WC
        /// fallback path) makes the session manager fall back to its heuristic.
        var locationType: HKWorkoutSessionLocationType

        // MARK: - Saving

        /// `true` from `.stop` until `endSession()` + log transfer completes.
        ///
        /// While `true` a full-screen "Saving…" overlay is shown.
        var isSaving: Bool = false

        // MARK: - Summary

        /// Mini-summary shown after the workout is saved (IOS-00098-D).
        ///
        /// The Watch is the primary session owner, so it presents the immediate
        /// summary from the `finishWorkout()` return value; detailed results entry
        /// happens later on iPhone (History). Dismissed via the Done button, which
        /// triggers `.delegate(.didFinishSaving)`.
        var summaryPhase: SummaryPhase = .hidden

        /// `true` once the workout is over — saving overlay or mini-summary showing.
        ///
        /// `AppFeatureAW` uses this to stop forwarding live-workout events
        /// (ticks, countdown, pause/resume) to a screen that describes a
        /// FINISHED workout: a new session starting on iPhone must not mutate it.
        var isPostWorkout: Bool { isSaving || summaryPhase != .hidden }

        // MARK: - Room Link

        /// Link to the coach's iPad during a class; idle unless a join was asked for.
        var roomLink: RoomLinkFeature.State

        // MARK: - Lifecycle

        init(
            elapsedSeconds: TimeInterval = 0,
            maxHeartRate: Int = 0,
            activityType: HKWorkoutActivityType = HKWorkoutActivityType(rawValue: 37)!, // .other
            locationType: HKWorkoutSessionLocationType = .unknown,
            joinCode: String? = nil
        ) {
            self.elapsedSeconds = elapsedSeconds
            self.maxHeartRate = maxHeartRate
            self.activityType = activityType
            self.locationType = locationType
            self.roomLink = RoomLinkFeature.State(joinCode: joinCode)
        }

    }

}
