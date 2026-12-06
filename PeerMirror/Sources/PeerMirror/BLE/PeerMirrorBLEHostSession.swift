//
//  PeerMirrorBLEHostSession.swift
//  HealthHub
//
//  Created by Sebastian Ściuba on 2026-05-25.
//

#if !os(watchOS)
import CoreBluetooth
import Foundation
import OSLog
import SharedModels

/// Host role w Bluetooth Low Energy — używana przez iPad (Gym Room display).
///
/// **Responsibilities**:
/// - Publikuje custom GATT service (`gymRoomServiceUUID`) jako BLE peripheral (`CBPeripheralManager`)
/// - Eksponuje dwa characteristics: HR Stream (write + notify) + Discovery Info (read)
/// - Indexuje peer'y po `deviceID` (per-install UUID z `HRSamplePayload`) — odporne na
///   `CBPeripheral.identifier` rotation (Apple rotuje per BLE connection cycle)
/// - Odbiera HR samples przez `didReceiveWrite` i forwarduje do callbacks
///
/// **Connection model**:
/// 1. iPhone scan + connect (BLE radio level — `central.identifier` rotujący)
/// 2. iPhone subscribes do HR characteristic — peripheral loguje, ale jeszcze nie emit'uje
///    (czekamy na pierwszy payload z `deviceID` — to nasze "logical identity")
/// 3. iPhone writes pierwszy `HRSamplePayload` → emit `.connected(deviceID:, nick:)`
/// 4. iPhone unsubscribe / out of range → emit `.disconnected(deviceID:)`
///
/// **Dwie mapy**: `connectedCentrals: [UUID: PeerInfo]` keyed po `deviceID` jest primary.
/// `centralToDevice: [UUID: UUID]` to reverse lookup — `didUnsubscribeFrom` delegate dostaje
/// tylko `central.identifier`, musimy go zmapować na `deviceID` żeby znaleźć peer'a.
///
/// **Lifecycle**: stworzona w `PeerMirrorService.startAdvertising`, dropped w `stopAdvertising`.
/// Wszystkie references są `let` lub `private var` dotykane tylko z delegate callbacks
/// na main queue (`CBPeripheralManager(queue: nil)`) → safe `@unchecked Sendable`.
///
/// Background mode: `bluetooth-peripheral` — the class stays on air and heart rate keeps arriving when the app is not in front.
public final class PeerMirrorBLEHostSession: NSObject, @unchecked Sendable {

    // MARK: - Logger

    static let logger = Logger(
        subsystem: "com.ss.WorkoutMirrorLive",
        category: "BLE-Host"
    )

    // MARK: - GATT

    /// BLE Peripheral Manager — publikuje serwis jako BLE peripheral, odbiera connections/writes.
    let peripheralManager: CBPeripheralManager

    /// HR Stream characteristic — writeWithoutResponse (data transport) + notify (presence detection).
    /// Notify nie wysyła danych — tylko sygnalizuje subscribe/unsubscribe dla connection tracking.
    let hrCharacteristic: CBMutableCharacteristic

    /// Discovery Info characteristic — read-only, zawiera displayName iPada jako UTF8 data.
    /// Umożliwia iPhone'm pobranie nazwy sali zamiast cryptic UUID.
    let discoveryInfoCharacteristic: CBMutableCharacteristic

    /// GATT Service — zawiera oba characteristics, publikowany przez peripheralManager.
    let service: CBMutableService

    // MARK: - State

    /// Display name iPada — publikowany w Discovery Info characteristic oraz advertisement data.
    let displayName: String

    /// Token aktywnej klasy (= `QRSessionPayload.token`) — validate'owany przy pierwszym
    /// `HRSamplePayload` z każdego peer'a. Mismatch = reject (peer ze starego QR ze
    /// poprzedniej klasy, lub atak replay). Walidacja **tylko on first connect** — subsequent
    /// HR updates są trust'owane, peer już zaakceptowany w `connectedCentrals`.
    let currentSessionToken: UUID

    /// Info o połączonym peerze — trzymane razem zamiast kilku map, żeby uniknąć desync'u.
    struct PeerInfo: Sendable {
        /// BLE radio identifier — może rotować przy kolejnym connection cycle (Apple privacy).
        let centralIdentifier: UUID
        /// Stabilny per-install identifier peer'a — primary key.
        let deviceID: UUID
        /// Display name.
        let nick: String
    }

    /// Aktualnie połączeni peer'y, keyed po `deviceID` (primary key).
    /// Pierwszy `HRSamplePayload` z danym `deviceID` emit'uje `.connected`,
    /// usunięcie wpisu (przez `didUnsubscribeFrom` lub `stop()`) emit'uje `.disconnected`.
    var connectedCentrals: [UUID: PeerInfo] = [:]

    /// Reverse lookup `central.identifier` → `deviceID`. Potrzebny w `didUnsubscribeFrom`,
    /// gdzie BLE delegate daje tylko `CBCentral.identifier`, a my musimy znaleźć
    /// `deviceID` żeby usunąć właściwy wpis z `connectedCentrals` i emit `.disconnected`.
    var centralToDevice: [UUID: UUID] = [:]

    /// Aktualny obiekt `CBCentral` per `deviceID` — potrzebny do PER-DEVICE notify
    /// (`updateValue(…, onSubscribedCentrals: [central])`) przy wysyłce recap na koniec
    /// zajęć. Trzymamy sam obiekt (nie identifier), bo `onSubscribedCentrals` wymaga
    /// `CBCentral`. Aktualizowany na każdym write (central rotuje przy reconnncie).
    var centralObjects: [UUID: CBCentral] = [:]

    /// Recap notifies the BLE stack refused to queue (`updateValue` returned `false`),
    /// re-sent oldest-first from `peripheralManagerIsReady(toUpdateSubscribers:)`.
    var pendingRecapNotifies: [(data: Data, central: CBCentral)] = []

    /// Peers the trainer took out of the class; their writes are refused until their link closes.
    private var removedDeviceIDs: Set<UUID> = []

    /// `central.identifier` → `deviceID` of removed peers that were told so, to clear the refusal once that link closes.
    private var removedCentrals: [UUID: UUID] = [:]

    /// Rejected writes per reason since the host started; unless verbose logs are on, only the first and every 50th is written.
    private var rejectedWriteCounts: [String: Int] = [:]

    /// Callback dla `.connected(deviceID:nick:)` i `.disconnected(deviceID:)` eventów.
    /// Wywoływane z main thread (CBPeripheralManager delegate queue = nil).
    let onPeerEvent: @Sendable (PeerEvent) -> Void

    /// Callback dla HR sample payload'ów odebranych od centralów.
    /// Wywoływane z main thread, forwarded do samplesStream w service.
    let onSample: @Sendable (HRSamplePayload) -> Void

    // MARK: - Init

    public init(
        displayName: String,
        sessionToken: UUID,
        onPeerEvent: @escaping @Sendable (PeerEvent) -> Void,
        onSample: @escaping @Sendable (HRSamplePayload) -> Void
    ) {
        self.displayName = displayName
        self.currentSessionToken = sessionToken
        self.onPeerEvent = onPeerEvent
        self.onSample = onSample

        // HR Stream: writeWithoutResponse (data path) + notify (presence path).
        // Notify nie służy do wysyłania danych — tylko do detection subscribe/unsubscribe.
        self.hrCharacteristic = CBMutableCharacteristic(
            type: BLEServiceConstants.hrStreamCharacteristicUUID,
            properties: [.writeWithoutResponse, .notify],
            value: nil,
            permissions: [.writeable]
        )

        // Discovery Info: read-only z cached value. PoC: UTF8(displayName).
        // Future: JSON `{roomName, sessionId, capacity}` (IPAD-0096+).
        let infoPayload = Data(displayName.utf8)
        self.discoveryInfoCharacteristic = CBMutableCharacteristic(
            type: BLEServiceConstants.discoveryInfoCharacteristicUUID,
            properties: [.read],
            value: infoPayload,
            permissions: [.readable]
        )

        let gattService = CBMutableService(
            type: BLEServiceConstants.gymRoomServiceUUID,
            primary: true
        )
        gattService.characteristics = [hrCharacteristic, discoveryInfoCharacteristic]
        self.service = gattService

        // queue: nil → main queue. Wszystkie callbacks main-thread.
        self.peripheralManager = CBPeripheralManager(delegate: nil, queue: nil)
        super.init()
        self.peripheralManager.delegate = self
    }

    // MARK: - Public

    public func stop() {
        // Wyślij "class ended" notify do wszystkich subskrybowanych peers PRZED teardown.
        // Sentinel byte 0xFF (1 byte, distinct od JSON HR payloads ~150 bytes). Peer-side
        // reagent na to żeby reset state + zniknąć z toolbar icon, NIE schodzić do .searching.
        HostDiagnosticsSink.write("host stopping — \(connectedCentrals.count) peer(s) connected")
        broadcastClassEnded()

        peripheralManager.stopAdvertising()
        peripheralManager.removeAllServices()
        for (deviceID, _) in connectedCentrals {
            onPeerEvent(.disconnected(deviceID: deviceID, reason: .hostTeardown))
        }
        connectedCentrals.removeAll()
        centralToDevice.removeAll()
        centralObjects.removeAll()
        pendingRecapNotifies.removeAll()
        removedDeviceIDs.removeAll()
        removedCentrals.removeAll()
        Self.logger.info("Host stopped")
    }

    /// Takes one peer out of the class: tells it the class is over and refuses its later writes.
    func removePeer(deviceID: UUID) {
        removedDeviceIDs.insert(deviceID)
        let central = centralObjects.removeValue(forKey: deviceID)
        // Only a registered peer has a live link; one out of range learns it on its next write.
        if let info = connectedCentrals.removeValue(forKey: deviceID) {
            centralToDevice.removeValue(forKey: info.centralIdentifier)
            if let central { notifyClassEnded(to: central, removedDeviceID: deviceID) }
        }
        HostDiagnosticsSink.write("removed by the trainer: deviceID=\(deviceID.uuidString.prefix(8))")
        onPeerEvent(.disconnected(deviceID: deviceID, reason: .removedByHost))
    }

    /// Broadcast "class ended" sentinel byte (0xFF) do wszystkich subskrybowanych centrals
    /// przez BLE notify channel na `hrCharacteristic`. Peer-side handler w
    /// `PeerMirrorBLEPeerSession+CBPeripheralDelegate.didUpdateValueFor` detect'uje sentinel
    /// (1 byte = 0xFF) i emit'uje `.classEnded` event.
    ///
    /// `onSubscribedCentrals: nil` = broadcast do wszystkich. Returns false jeśli BLE queue
    /// jest full (i wtedy `peripheralManagerIsReadyToUpdateSubscribers` byłby callback'em
    /// retry), ale dla single-byte payload + małej liczby peerów ~zawsze success.
    private func broadcastClassEnded() {
        let sentinel = Data([0xFF])
        let success = peripheralManager.updateValue(
            sentinel,
            for: hrCharacteristic,
            onSubscribedCentrals: nil
        )
        Self.logger.info("Class ended broadcast — success=\(success)")
        HostDiagnosticsSink.write("class ended broadcast — success=\(success)")
    }

    /// Counts a rejected write by reason, so a peer that keeps writing cannot flood the diagnostics; verbose logs keep every one.
    private func noteRejectedWrite(kind: String, detail: @autoclosure () -> String) {
        let count = (rejectedWriteCounts[kind] ?? 0) + 1
        rejectedWriteCounts[kind] = count
        guard WorkoutLogStore.isVerboseEnabled || count == 1 || count % 50 == 0 else { return }
        HostDiagnosticsSink.write("write rejected — \(kind) (\(count) so far): \(detail())")
    }

    /// `domain#code: text` for a diagnostic line; the CoreBluetooth code names the cause.
    private static func reasonText(for error: any Error) -> String {
        let nsError = error as NSError
        return "\(nsError.domain)#\(nsError.code): \(nsError.localizedDescription)"
    }

    /// Names what a refused payload tried to join with: the typed code, or the scanned token.
    private static func refusedCredentialText(for payload: HRSamplePayload) -> String {
        if let joinCode = payload.joinCode { return "join code=\(joinCode)" }
        return "session token=\(payload.sessionToken.uuidString.prefix(8))"
    }

    /// Short text for a payload that failed to decode; a write cut short shows up as `dataCorrupted`.
    private static func decodeFailureText(for error: any Error) -> String {
        guard let decodingError = error as? DecodingError else { return "\(error)" }
        switch decodingError {
        case .dataCorrupted(let context):
            return "dataCorrupted (\(context.debugDescription))"
        case .keyNotFound(let key, _):
            return "keyNotFound (\(key.stringValue))"
        case .typeMismatch(_, let context), .valueNotFound(_, let context):
            return "type or value problem at \(context.codingPath.map(\.stringValue).joined(separator: "."))"
        @unknown default:
            return "unknown decoding error"
        }
    }
}

// MARK: - CBPeripheralManagerDelegate

extension PeerMirrorBLEHostSession: CBPeripheralManagerDelegate {

    public func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        switch peripheral.state {
        case .poweredOn:
            peripheral.add(service)
            let advertisementData: [String: Any] = [
                CBAdvertisementDataServiceUUIDsKey: [BLEServiceConstants.gymRoomServiceUUID],
                CBAdvertisementDataLocalNameKey: displayName
            ]
            peripheral.startAdvertising(advertisementData)
            Self.logger.info("Advertising started as \(self.displayName, privacy: .public)")
            HostDiagnosticsSink.write("state: poweredOn — service added, advertising requested as \(displayName)")

        case .poweredOff:
            Self.logger.error("Bluetooth powered off")
            HostDiagnosticsSink.write("state: poweredOff")

        case .unauthorized:
            Self.logger.error("Bluetooth permission denied")
            HostDiagnosticsSink.write("state: unauthorized — Bluetooth permission denied")

        case .unsupported:
            Self.logger.error("Bluetooth LE unsupported on this device")
            HostDiagnosticsSink.write("state: unsupported — no Bluetooth LE on this device")

        case .resetting:
            // Transient state — system rebuilds BLE stack. Recovery jest implicit:
            // po .resetting → .poweredOn Apple, `peripheral.add(service)` + `startAdvertising`
            // odpalą się ponownie z gałęzi `.poweredOn`.
            Self.logger.warning("BLE stack resetting — peripheral connections will re-establish after .poweredOn")
            HostDiagnosticsSink.write("state: resetting — BLE stack rebuild")

        case .unknown:
            Self.logger.debug("Peripheral state .unknown (initial transient state)")

        @unknown default:
            Self.logger.debug("Peripheral state: \(peripheral.state.rawValue)")
        }
    }

    public func peripheralManager(
        _ peripheral: CBPeripheralManager,
        didAdd service: CBService,
        error: Error?
    ) {
        if let error {
            Self.logger.error("Failed to add service: \(error.localizedDescription, privacy: .public)")
            HostDiagnosticsSink.write("add service FAILED: \(Self.reasonText(for: error))")
        }
    }

    /// Logs whether advertising really began; the system reports a failure only here.
    public func peripheralManagerDidStartAdvertising(
        _ peripheral: CBPeripheralManager,
        error: Error?
    ) {
        if let error {
            Self.logger.error("Advertising failed: \(error.localizedDescription, privacy: .public)")
            HostDiagnosticsSink.write("advertising FAILED: \(Self.reasonText(for: error))")
        } else {
            HostDiagnosticsSink.write("advertising started")
        }
    }

    public func peripheralManager(
        _ peripheral: CBPeripheralManager,
        central: CBCentral,
        didSubscribeTo characteristic: CBCharacteristic
    ) {
        guard characteristic.uuid == BLEServiceConstants.hrStreamCharacteristicUUID else { return }
        // No-op emit: czekamy na pierwszy `HRSamplePayload` z `deviceID` żeby zaindexować
        // peer'a po stabilnym identifierze (subscribe sam daje tylko BLE-level `central.identifier`).
        // Tile w UI pojawi się przy pierwszym sample (latency typowo <2s).
        Self.logger.info("Central subscribed: \(central.identifier.uuidString, privacy: .public)")
        HostDiagnosticsSink.write("central subscribed: id=\(central.identifier.uuidString.prefix(8)) maxUpdate=\(central.maximumUpdateValueLength) B")
    }

    public func peripheralManager(
        _ peripheral: CBPeripheralManager,
        central: CBCentral,
        didUnsubscribeFrom characteristic: CBCharacteristic
    ) {
        guard characteristic.uuid == BLEServiceConstants.hrStreamCharacteristicUUID else { return }
        let identifier = central.identifier
        // The removed peer closed its link, so it may join again with a fresh scan or code.
        if let removedDeviceID = removedCentrals.removeValue(forKey: identifier) {
            removedDeviceIDs.remove(removedDeviceID)
            HostDiagnosticsSink.write("removed peer closed its link: deviceID=\(removedDeviceID.uuidString.prefix(8))")
            return
        }
        // Delegate daje nam tylko BLE-level `central.identifier` — używamy reverse lookup
        // żeby znaleźć `deviceID` i wyciągnąć właściwy wpis z `connectedCentrals`.
        guard let deviceID = centralToDevice.removeValue(forKey: identifier),
              let info = connectedCentrals.removeValue(forKey: deviceID) else {
            // Subscribe bez żadnego write — nic nie emit'owaliśmy, nie ma czego cofać.
            Self.logger.info("Central unsubscribed without registered deviceID: \(identifier.uuidString, privacy: .public)")
            HostDiagnosticsSink.write("central unsubscribed without a registered deviceID: id=\(identifier.uuidString.prefix(8))")
            return
        }
        // Emit `.suspended` (NIE `.disconnected`) — service buforuje 10s grace period,
        // peer może wrócić w tym oknie i wtedy emit'ujemy `.reconnected` zamiast `.disconnected`.
        onPeerEvent(.suspended(deviceID: deviceID, nick: info.nick))
        HostDiagnosticsSink.write("central unsubscribed: id=\(identifier.uuidString.prefix(8)) deviceID=\(deviceID.uuidString.prefix(8)) nick=\(info.nick)")
        Self.logger.info(
            "Peer suspended deviceID=\(deviceID.uuidString.prefix(8), privacy: .public) nick=\(info.nick, privacy: .public) — entering grace period"
        )
    }

    public func peripheralManager(
        _ peripheral: CBPeripheralManager,
        didReceiveWrite requests: [CBATTRequest]
    ) {
        for request in requests {
            guard request.characteristic.uuid == BLEServiceConstants.hrStreamCharacteristicUUID else { continue }
            guard let data = request.value else {
                noteRejectedWrite(kind: "no value", detail: "central=\(request.central.identifier.uuidString.prefix(8))")
                continue
            }
            let payload: HRSamplePayload
            do {
                payload = try JSONDecoder().decode(HRSamplePayload.self, from: data)
            } catch {
                noteRejectedWrite(kind: "not decodable", detail: "\(data.count) B, \(Self.decodeFailureText(for: error)), central=\(request.central.identifier.uuidString.prefix(8))")
                continue
            }

            HostDiagnosticsSink.trace(
                "[HR rx\(payload.seq.map { " #\($0)" } ?? "")] \(payload.bpm) bpm — dev=\(payload.deviceID.uuidString.prefix(8)) size=\(data.count) B \(payload.traceFlags) phone to iPad \(Int(Date().timeIntervalSince(payload.timestamp) * 1000)) ms, includes the clock offset"
            )

            let identifier = request.central.identifier
            let deviceID = payload.deviceID

            // A removed peer that still writes missed the signal or came back in range: tell it again, take nothing.
            if removedDeviceIDs.contains(deviceID) {
                if !payload.endOfClass { notifyClassEnded(to: request.central, removedDeviceID: deviceID) }
                noteRejectedWrite(kind: "removed by the trainer", detail: "deviceID=\(deviceID.uuidString.prefix(8))")
                continue
            }

            // Graceful disconnect: peer wysłał goodbye payload (Leave tap lub workout end
            // z HK). Skip grace period — emit `.disconnected` natychmiast, usuń peer state.
            // Service patrząc na `.disconnected` cancel'uje pending grace timer (jeśli był)
            // i broadcast'uje event do reducer'a, który od razu usunie tile z UI.
            if payload.endOfClass {
                if let info = connectedCentrals.removeValue(forKey: deviceID) {
                    centralToDevice.removeValue(forKey: info.centralIdentifier)
                    centralObjects.removeValue(forKey: deviceID)
                    onPeerEvent(.disconnected(deviceID: deviceID, reason: .goodbye))
                    HostDiagnosticsSink.write("goodbye: deviceID=\(deviceID.uuidString.prefix(8)) nick=\(info.nick)")
                    Self.logger.info(
                        "Peer ended class gracefully — deviceID=\(deviceID.uuidString.prefix(8), privacy: .public) nick=\(info.nick, privacy: .public)"
                    )
                } else {
                    // Edge case: goodbye payload przyszedł od peer'a który nie był w connectedCentrals
                    // (np. host już cancel'ował go w stop()). Log + skip.
                    HostDiagnosticsSink.write("goodbye from an unknown peer: deviceID=\(deviceID.uuidString.prefix(8))")
                    Self.logger.info(
                        "Goodbye from unknown peer deviceID=\(deviceID.uuidString.prefix(8), privacy: .public) — skipping"
                    )
                }
                continue  // NIE forward'uj onSample dla goodbye (bpm=0, no real data)
            }

            // Pierwszy write z tym `deviceID` — validate token, emit `.connected` jeśli match.
            // Jeśli ten sam `deviceID` przychodzi z innego `central.identifier` (BLE radio
            // rotation po reconnect), nie emit'ujemy ponownego `.connected` ani nie
            // validate'ujemy tokenu — peer już zweryfikowany.
            if connectedCentrals[deviceID] == nil {
                guard JoinCode.admits(payload, classToken: currentSessionToken) else {
                    let refused = Self.refusedCredentialText(for: payload)
                    Self.logger.warning(
                        "Rejected peer with invalid \(refused, privacy: .public) — deviceID=\(deviceID.uuidString.prefix(8), privacy: .public) nick=\(payload.nick, privacy: .public)"
                    )
                    noteRejectedWrite(kind: payload.joinCode == nil ? "invalid session token" : "invalid join code", detail: "deviceID=\(deviceID.uuidString.prefix(8)) \(refused)")
                    notifySessionRejected(to: request.central)
                    // NIE forward'ujemy onSample dla odrzuconych peer'ów — żaden tile
                    // ani %HR update'ów dla nieautoryzowanego connection.
                    continue
                }
                let info = PeerInfo(
                    centralIdentifier: identifier,
                    deviceID: deviceID,
                    nick: payload.nick
                )
                connectedCentrals[deviceID] = info
                centralToDevice[identifier] = deviceID
                onPeerEvent(.connected(deviceID: deviceID, nick: payload.nick))
                Self.logger.info(
                    "Peer registered deviceID=\(deviceID.uuidString.prefix(8), privacy: .public) nick=\(payload.nick, privacy: .public) central=\(identifier.uuidString, privacy: .public)"
                )
            }

            // Zawsze zapamiętaj aktualny central dla tego peera — po reconnncie BLE radio
            // identifier rotuje, więc świeży write niesie aktualny obiekt do per-device notify.
            centralObjects[deviceID] = request.central

            onSample(payload)
        }
        // writeWithoutResponse nie wymaga `respond(to:withResult:)`.
    }

    /// Tells one removed peer the class is over for it: the `0xFF` byte every build already understands.
    private func notifyClassEnded(to central: CBCentral, removedDeviceID deviceID: UUID) {
        removedCentrals[central.identifier] = deviceID
        // Not parked when the queue is full: the peer's next refused write sends it again.
        _ = peripheralManager.updateValue(Data([0xFF]), for: hrCharacteristic, onSubscribedCentrals: [central])
    }

    /// Tells one peer its session token or join code was refused: a single `0xFD` byte on `hrCharacteristic`, so it stops writing and asks for a new scan.
    private func notifySessionRejected(to central: CBCentral) {
        // Not parked when the queue is full: the phone's next rejected write sends it again.
        _ = peripheralManager.updateValue(Data([0xFD]), for: hrCharacteristic, onSubscribedCentrals: [central])
    }

    /// Wysyła per-device recap (wynik zajęć) do jednego uczestnika przez `hrCharacteristic`,
    /// prefiksem `0xFE` odróżniony od HR-JSON i od `0xFF` (classEnded). Adresowany do
    /// konkretnego `CBCentral` (`onSubscribedCentrals: [central]`), więc pozostali peerzy
    /// go nie odbierają. No-op gdy peer nie ma znanego central (rozłączony/wyszedł).
    func sendRecap(_ payload: ClassRecapPayload, toDeviceID deviceID: UUID) {
        guard let central = centralObjects[deviceID] else {
            Self.logger.info("Recap skipped — no central for deviceID=\(deviceID.uuidString.prefix(8), privacy: .public)")
            return
        }
        guard let json = try? JSONEncoder().encode(payload) else { return }
        var data = Data([0xFE])
        data.append(json)
        let success = peripheralManager.updateValue(data, for: hrCharacteristic, onSubscribedCentrals: [central])
        if !success {
            // BLE queue full — park for re-send when the stack signals readiness.
            pendingRecapNotifies.append((data, central))
        }
        Self.logger.info("Recap sent to deviceID=\(deviceID.uuidString.prefix(8), privacy: .public) place=\(payload.place) success=\(success)")
    }

    public func peripheralManagerIsReady(toUpdateSubscribers peripheral: CBPeripheralManager) {
        // Drain recap notifies the BLE stack refused earlier. Oldest-first; stop at
        // the first refusal — the stack calls back again when it frees up.
        while let pending = pendingRecapNotifies.first {
            guard peripheralManager.updateValue(pending.data, for: hrCharacteristic, onSubscribedCentrals: [pending.central]) else { return }
            pendingRecapNotifies.removeFirst()
        }
    }
}
#endif
