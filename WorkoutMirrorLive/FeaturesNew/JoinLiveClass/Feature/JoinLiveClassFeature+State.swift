//
//  JoinLiveClassFeature+State.swift
//  WorkoutMirrorLive
//
//  Created by Sebastian Ściuba on 23/05/2026.
//

import ComposableArchitecture
import Foundation
import SharedModels

extension JoinLiveClassFeature {

    @ObservableState
    struct State {

        /// The nickname sent to the host, copied from the profile; empty until the profile has one.
        /// Klucz w camelCase (KVO nie pozwala na kropki) — TODO: przenieść do `AppStorageKeys`.
        @Shared(.appStorage("joinLiveClassNick"))
        var nick: String = ""

        /// Whether the profile has a nickname; without one, Join asks for it before the scanner opens.
        var hasNickname: Bool = false

        /// The sheet asking for the nickname, when it is open.
        @Presents var nicknamePrompt: NicknamePromptFeature.State?

        /// Stabilny identyfikator urządzenia peer'a (per-install na iPhone).
        /// Generowany raz przy pierwszym uruchomieniu, persystowany w AppStorage.
        /// Wysyłany w każdym `HRSamplePayload` jako primary key — host indexuje
        /// po nim `connectedCentrals`, dzięki czemu reconnect detection działa
        /// niezależnie od `CBPeripheral.identifier` (Apple rotuje per BLE cycle).
        @Shared(.appStorage("joinLiveClassDeviceID"))
        var deviceIDString: String = UUID().uuidString

        /// Decoded `deviceID` jako UUID. Force-unwrap bezpieczny: default value
        /// (`UUID().uuidString`) zawsze daje format który `UUID(uuidString:)` parsuje.
        var deviceID: UUID {
            UUID(uuidString: deviceIDString)!
        }

        /// Aktualna faza UI.
        var phase: Phase = .idle

        /// Whether `.connectionLost` came from the host refusing the token rather than from the 5-minute timeout.
        var isSessionRejected: Bool = false

        /// Maksymalny HR athlety, propagowany z parent `SessionFeature` przy creation
        /// w `.joinLiveClassToolbarButtonTapped` i aktualizowany przy `.setMaxHR`.
        /// Default 190 jako fallback gdy parent nie zdążył jeszcze obliczyć
        /// (race przy szybkim joinLiveClass tap przed `makeCalculationForSession`).
        var maxHeartRate: Int = 190

        /// Mirror of the LiveSession effort points counter, synced by the parent
        /// `SessionFeature` on every metrics tick. ONE accumulator (LiveSession's)
        /// feeds both the on-screen counter and every BLE payload — the number on
        /// the GymRoom tile is literally the number the athlete sees on their phone.
        var currentEffortPoints: Int = 0

        /// Mirror of `LiveSessionFeature.isSensorStale` (IOS-00100-C), synced by
        /// the parent alongside `currentEffortPoints`. Rides in every BLE payload
        /// so the host tile can show "sensor out of range" instead of presenting
        /// the frozen last-known HR as live.
        var isSensorStale: Bool = false

        /// Last HR-strap disconnect reason from the local BLE layer (`nil` = connected).
        /// Subscribed directly from `bluetoothClient` (unlike `isSensorStale`, which the
        /// parent bridges) and attached to every payload so the host logs WHY the strap
        /// dropped, not just that it went stale. iPhoneStandalone only — watchPrimary has
        /// no BLE strap, so it stays `nil`.
        var lastDisconnectReason: SensorDisconnectReason?

        /// Mirror of `SessionFeature.isWatchConnectionLost`, synced by the parent
        /// alongside `isSensorStale`. Rides in every payload so the host can log when
        /// the Watch↔iPhone link dropped. watchPrimary only — always `false` on
        /// iPhoneStandalone (no Watch link).
        var watchLinkLost: Bool = false

        /// Mirror of `LiveSessionFeature.isWorkoutPaused`, synced by the parent; rides in every payload.
        var isWorkoutPaused: Bool = false

        /// Last metrics sample sent to the host — re-sent when the pause state changes between samples.
        var lastSentMetrics: WorkoutMetrics?

        /// Number of the last reading this iPhone numbered itself, counting down from zero; used only while verbose logs are on.
        var localTraceSeq = 0

        /// Zdekodowany QR payload po scan'ie. `nil` = jeszcze nie scanned.
        /// Ephemeral — NIE persistujemy. Reset na `.leaveTapped` wymusza ponowny scan
        /// przy następnym Join. `sessionToken` z payload'u wysyłany w `HRSamplePayload`.
        var scannedQRPayload: QRSessionPayload?

        /// `true` from a scan until the first registration is sent; tells the host this join was the athlete's own act.
        var isManualJoinPending: Bool = false

        /// Czy QR scanner (fullScreenCover) jest aktualnie widoczny.
        /// Set przez `.joinTapped`, unset przez `.qrScanned` (po successful scan)
        /// lub `.scannerDismissed` (gdy user swipe-down bez scanowania).
        var isShowingScanner: Bool = false
    }

    enum Phase: Equatable, Sendable {
        case idle
        case searching
        case connected

        /// Po 5 min w `.searching` bez reconnectu — host już nas usunął. Terminalny
        /// stan z opcją ponownego skanu QR. Trening HK leci dalej niezależnie.
        case connectionLost
    }
}
