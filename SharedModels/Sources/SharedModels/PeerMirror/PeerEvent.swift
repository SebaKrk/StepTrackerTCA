//
//  PeerEvent.swift
//  SharedModels
//
//  Created by Sebastian Ściuba on 23/05/2026.
//

import Foundation

/// Event lifecycle peera w sesji peer-to-peer (Bluetooth Low Energy).
///
/// **Primary key = `deviceID`** (per-install UUID z `HRSamplePayload`). Host indexuje
/// `connectedCentrals` po `deviceID`, dzięki czemu reconnect detection działa
/// niezależnie od `CBPeripheral.identifier` (Apple rotuje per BLE connection cycle).
/// `nick` jest tylko display name — może się powtarzać między peerami.
///
/// **Lifecycle dla hosta (iPad)**:
/// - `.connected` — nowy peer (lub reconnect z service-side detection został wcześniej
///   przemapowany na `.reconnected`)
/// - `.suspended` — peer BLE-unsubscribed; kafelek w UI wchodzi w stan `reconnecting`,
///   host czeka 10s grace period (w `PeerMirrorService.disconnectingPeers`)
/// - `.reconnected` — w grace window przyszedł nowy payload z **tym samym `deviceID`**;
///   service cancel'uje timer i emit'uje ten event (NIE `.connected`)
/// - `.disconnected` — final removal (grace timeout, host `stop()`, lub explicit reject)
///
/// **Lifecycle dla peer'a (iPhone)**: tylko `.connected` / `.disconnected` — peer-side
/// nie używa buffering'u (host orchestrates), tylko binary connection state z perspektywy peer'a.
public enum PeerEvent: Sendable, Equatable {
    case connected(deviceID: UUID, nick: String)
    case suspended(deviceID: UUID, nick: String)
    case reconnected(deviceID: UUID, nick: String)
    case disconnected(deviceID: UUID, reason: DisconnectReason)

    /// Why the peer was finally removed — disambiguates `.disconnected` between the
    /// athlete's own action, a radio failure, and class end. `String` raw value so
    /// logs can print it directly.
    public enum DisconnectReason: String, Sendable, Equatable {
        /// Peer announced leaving (goodbye payload — Leave tap or workout end).
        case goodbye
        /// Peer never returned within the grace window after `.suspended`.
        case graceExpired
        /// Host ended the class / stopped advertising.
        case hostTeardown
        /// Host only: the trainer took this one peer out of the class.
        case removedByHost
        /// Peer-side (iPhone) only: the BLE link to the host dropped.
        case connectionLost
    }

    /// Host (iPad) zakończył klasę — broadcast do wszystkich subskrybowanych peers przez
    /// BLE notify channel (`peripheralManager.updateValue` z sentinel byte 0xFF).
    /// Peer-side: reducer reset state (phase=.idle, delegate.didLeave) — toolbar icon znika.
    /// NIE peer-specific (host nie wie kto wciąż subskrybuje), więc bez deviceID.
    case classEnded

    /// Host wysłał uczestnikowi jego wynik zajęć (per-device, `0xFE`-prefiksowany payload
    /// na `hrCharacteristic`, tuż przed `classEnded`/`stopAdvertising`). `deviceID` w
    /// payloadzie adresuje odbiorcę — peer stąd zapisuje pending class recap (IOS-00104-C).
    case recapReceived(ClassRecapPayload)

    /// Peer-side (iPhone) only: the host refused this phone's session token, so the QR code must be scanned again.
    case sessionRejected
}
