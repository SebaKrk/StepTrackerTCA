//
//  RoomLinkFeature+State.swift
//  WorkoutMirror Watch App
//
//  Created by Sebastian Ściuba on 04/12/2026.
//

import ComposableArchitecture
import SharedModels

/// Implementation of `RoomLinkFeature` state.
extension RoomLinkFeature {

    /// Where the link to the coach's iPad stands.
    enum Phase: Equatable {

        /// No class was asked for; nothing is sent.
        case idle

        /// Looking for the iPad, for the first time or after the link dropped.
        case searching

        /// The iPad takes the readings.
        case connected

        /// The iPad did not come back in time; the search was given up.
        case connectionLost

        /// The iPad refused the code.
        case rejected

        /// No nickname came from the iPhone yet, so the coach's board would have no name to show.
        case needsNickname
    }

    /// One heart-rate reading as the workout knows it, ready to become a payload.
    struct Reading: Equatable {

        /// Heart rate in beats per minute.
        let heartRate: Int

        /// Maximum heart rate the zones are counted from; `0` when unknown.
        let maxHeartRate: Int

        /// Effort points collected so far in this workout.
        let effortPoints: Int

        /// Whether the workout is paused.
        let isPaused: Bool

        /// Whether the wrist sensor went silent and the value is the last known one.
        let isSensorStale: Bool
    }

    @ObservableState
    struct State: Equatable {

        /// Current phase of the link.
        var phase: Phase = .idle

        /// Code the class is joined with; `nil` when no join is wanted.
        var joinCode: String?

        /// Who the Watch is on the board, fixed for one join so the tile never splits.
        var identity: AthleteIdentity?

        /// `true` once a search has run long enough to suspect a weak signal; cleared when the search ends.
        var isSearchRunningLong: Bool = false

        /// `true` from a typed code until the first registration is sent; tells the host this join was the athlete's own act.
        var isManualJoinPending: Bool = false

        /// Last reading the workout forwarded; the goodbye takes its points from it.
        var lastReading: Reading?

        /// Code entry opened from the workout, to join or to correct a refused code.
        @Presents var codeEntry: CodeEntryFeature.State?

        /// `true` while the Watch is in a class or on its way into one.
        var isJoinRequested: Bool { phase == .searching || phase == .connected }

        /// `true` when a new join can be offered.
        var canJoin: Bool { phase == .idle || phase == .connectionLost || phase == .needsNickname }

        /// `true` while the Watch should ask the athlete to move closer to the iPad.
        var showsMoveCloserHint: Bool { phase == .searching && isSearchRunningLong }

        /// Creates the link; a code given here is joined as soon as the workout starts.
        init(joinCode: String? = nil) {
            self.joinCode = joinCode
        }
    }
}
