import Foundation

/// 上游 DownloadListNavigationPolicy.kt 的 Swift 对照：下载任务点击目标与全部暂停/继续包含条件。
enum DownloadTaskClickTarget: Equatable { case offlinePlayer, onlinePlayer }

enum DownloadListNavigationPolicy {
    static func resolveClickTarget(record: DownloadRecord, isNetworkAvailable: Bool, playableOffline: Bool? = nil) -> DownloadTaskClickTarget? {
        let offline = playableOffline ?? isPlayableOffline(record)
        if offline { return .offlinePlayer }
        if record.completed && isNetworkAvailable { return .onlinePlayer }
        return nil
    }

    static func shouldPauseAllInclude(_ record: DownloadRecord) -> Bool {
        let status = DownloadStatus(rawValue: record.status ?? "") ?? .queued
        return status == .downloading || status == .queued
    }

    static func shouldContinueAllInclude(_ record: DownloadRecord) -> Bool {
        let status = DownloadStatus(rawValue: record.status ?? "") ?? .queued
        return status == .paused || status == .failed
    }

    static func isPlayableOffline(_ record: DownloadRecord) -> Bool {
        record.completed || record.status == DownloadStatus.completed.rawValue
    }

    static func resolveOfflineDownloadFile(record: DownloadRecord, directory: URL) -> URL? {
        guard isPlayableOffline(record) else { return nil }
        let file = directory.appendingPathComponent(record.videoPath)
        return FileManager.default.fileExists(atPath: file.path) ? file : nil
    }
}