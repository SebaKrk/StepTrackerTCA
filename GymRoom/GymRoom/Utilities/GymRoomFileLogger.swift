//
//  GymRoomFileLogger.swift
//  GymRoom
//
//  Created by Sebastian Ściuba on 25/06/2026.
//

import Foundation
import SharedModels

/// File-based logger dla iPad GymRoom — analog `WorkoutFileLogger` z SharedModels
/// (używany w WorkoutMirrorLive iPhone). Zapisuje timestamped events do plików
/// `ipad_gymroom_log_<timestamp>.txt` w `Documents/`. Pliki dostępne w **Files.app**
/// na iPadzie (gdy `UIFileSharingEnabled = YES` w Info.plist), do exportu na Mac.
///
/// **Use case**: diagnostyka peer connect/disconnect, session lifecycle, BLE state.
/// Plikowy log uzupełnia `Logger.gymRoom` (unified Logger) — gdy nie ma USB +
/// Console.app, można sczytać plik na iPadzie i wysłać.
///
/// **Prefix convention** (jak w WorkoutFileLogger):
/// - `[Class]` — session lifecycle (start, end, ERROR)
/// - `[Session]` — DB persistence events
/// - `[Peer]` — peer connect/suspend/reconnect/disconnect
/// - `[BLE-Host]` — iPad BLE host: state, advertising, subscriptions, rejected writes
/// - `[Lifecycle]` — app in background, device lock, thermal state, low power mode
///
/// **Debug-only** — wszystkie metody są no-op w release builds.
public actor GymRoomFileLogger {

    public static let shared = GymRoomFileLogger()

    // MARK: - Private

    private var startDate: Date = Date()

    /// Plik = `ipad_gymroom_log_<unix_timestamp>.txt`. Nowy timestamp przy każdym
    /// `reset()`, czyli **nowy plik per klasa** — dzięki temu pliki nie rosną
    /// niekontrolowanie (każda klasa to osobny readable plik).
    private var fileURL: URL {
        let timestamp = Int(startDate.timeIntervalSince1970)
        return FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ipad_gymroom_log_\(timestamp).txt")
    }

    /// `false` until the first `reset()`, so lines before any class started do not create stray files.
    private var isFileStarted = false

    private let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss.SSS"
        return f
    }()

    // MARK: - Public API

    /// Reset — nowy plik z headerem. Wołać na class start (`.startTapped` reducer
    /// action). Debug-only.
    public func reset() {
        #if DEBUG
        guard GymRoomLogSettings.isRecordingEnabled else {
            // A class started with recording off must not append to the previous class's file.
            isFileStarted = false
            return
        }
        startDate = Date()
        isFileStarted = true
        let header = "=== GymRoom Class Log \(startDate) ===\napp \(WorkoutLogStore.appVersionText) · OS \(ProcessInfo.processInfo.operatingSystemVersionString) · verbose=\(WorkoutLogStore.isVerboseEnabled) · lines local time with milliseconds, utc offset \(WorkoutLogStore.utcOffsetText)\n"
        try? header.write(to: fileURL, atomically: true, encoding: .utf8)
        #endif
    }

    /// Appends a timestamped line to the current log file; `date` is when the event happened. Debug-only.
    public func log(_ message: String, at date: Date = Date()) {
        #if DEBUG
        guard isFileStarted, GymRoomLogSettings.isRecordingEnabled else { return }
        let time = timeFormatter.string(from: date)
        let line = "[\(time)] \(message)\n"
        append(line)
        #endif
    }

    /// URL bieżącego pliku log'u — przydatne dla share sheet / export UI.
    public func currentFileURL() -> URL { fileURL }

    // MARK: - Private

    private func append(_ line: String) {
        guard let data = line.data(using: .utf8) else { return }
        if let handle = try? FileHandle(forWritingTo: fileURL) {
            // Throwing calls only (the others crash on a full disk); a failed seek must not write at offset 0.
            if (try? handle.seekToEnd()) != nil {
                try? handle.write(contentsOf: data)
            }
            try? handle.close()
        } else {
            try? data.write(to: fileURL)
        }
    }
}
