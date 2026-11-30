//
//  ScanRunStore.swift
//  SharedModels
//
//  Created by Sebastian Ściuba
//

import Foundation

/// Knows where the plan scan dumps live: lists them, prunes old ones and removes them all.
public enum ScanRunStore {

    // MARK: - Limits

    /// Scans kept per device; older ones are deleted.
    public static let runLimit = 3

    // MARK: - Recording

    /// Whether scans are saved: always in debug builds, the user's choice in release.
    public static var isRecordingEnabled: Bool {
        #if DEBUG
        true
        #else
        UserDefaults.standard.bool(forKey: AppStorageKeys.planScanRecording)
        #endif
    }

    // MARK: - Location

    /// Folder holding one subfolder per scan — outside Documents, so Files.app and iCloud backup never see them.
    public static var directory: URL { preparedDirectory }

    // MARK: - Files

    /// Every saved scan folder, newest first; the folder name is the start time, so the name sorts by date.
    public static func runFolders() -> [URL] {
        let contents = try? FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: [.isDirectoryKey]
        )
        return (contents ?? [])
            .filter { (try? $0.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }
    }

    /// Deletes the scans beyond the limit; `current` is never touched.
    public static func prune(keeping current: URL? = nil) {
        for folder in runFolders().dropFirst(runLimit) where folder.lastPathComponent != current?.lastPathComponent {
            try? FileManager.default.removeItem(at: folder)
        }
    }

    /// Deletes every saved scan — turning saving off must leave nothing behind.
    public static func removeAll() {
        let contents = try? FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil
        )
        for item in contents ?? [] {
            try? FileManager.default.removeItem(at: item)
        }
    }

    // MARK: - Private

    /// Created once per launch; the folder is excluded from backups.
    private static let preparedDirectory: URL = {
        var folder = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ScanRuns", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? folder.setResourceValues(values)
        return folder
    }()
}
