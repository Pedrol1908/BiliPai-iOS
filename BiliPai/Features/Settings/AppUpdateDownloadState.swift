import Foundation

/// 上游 AppUpdateDownloadState.kt 的 Swift 对照：应用更新下载状态机与进度计算。
enum AppUpdateDownloadStatus: Equatable {
    case idle, queued, downloading, completed, failed
}

struct AppUpdateDownloadState: Equatable {
    var status: AppUpdateDownloadStatus = .idle
    var progress: Float = 0
    var downloadedBytes: Int64 = 0
    var totalBytes: Int64 = 0
    var filePath: String? = nil
    var errorMessage: String? = nil
    var checksumProvided: Bool = false
    var usedGitHubFallback: Bool = false
}

enum AppUpdateDownloadPolicy {
    static func startAppUpdateDownload(totalBytes: Int64) -> AppUpdateDownloadState {
        AppUpdateDownloadState(status: .downloading, progress: 0, downloadedBytes: 0, totalBytes: max(0, totalBytes))
    }

    static func updateAppUpdateDownloadProgress(current: AppUpdateDownloadState, downloadedBytes: Int64) -> AppUpdateDownloadState {
        let safeDownloaded = max(0, downloadedBytes)
        let progress: Float
        if current.totalBytes > 0 {
            progress = min(max(Float(safeDownloaded) / Float(current.totalBytes), 0), 1)
        } else { progress = 0 }
        var updated = current
        updated.status = .downloading
        updated.downloadedBytes = safeDownloaded
        updated.progress = progress
        updated.errorMessage = nil
        return updated
    }

    static func completeAppUpdateDownload(current: AppUpdateDownloadState, filePath: String) -> AppUpdateDownloadState {
        var updated = current
        updated.status = .completed
        updated.progress = 1
        updated.downloadedBytes = max(current.totalBytes, current.downloadedBytes)
        updated.filePath = filePath
        updated.errorMessage = nil
        return updated
    }

    static func failAppUpdateDownload(current: AppUpdateDownloadState, errorMessage: String) -> AppUpdateDownloadState {
        var updated = current
        updated.status = .failed
        updated.errorMessage = errorMessage
        return updated
    }
}