import Foundation

/// 上游 DownloadPersistencePolicy.kt 的 Swift 对照：恢复任务状态归一化与持久化变更判定。
enum DownloadPersistencePolicy {
    static func normalizeRestoredRecord(_ record: DownloadRecord) -> DownloadRecord {
        var normalized = record
        if normalized.completed {
            normalized.status = DownloadStatus.completed.rawValue
            normalized.progress = 1
            return normalized
        }
        switch normalized.status {
        case DownloadStatus.queued.rawValue, DownloadStatus.downloading.rawValue:
            normalized.status = DownloadStatus.queued.rawValue
        default:
            break
        }
        normalized.progress = DownloadProgressPolicy.sanitize(normalized.progress)
        return normalized
    }

    static func shouldPersistUpdate(previous: DownloadRecord, updated: DownloadRecord) -> Bool {
        previous.status != updated.status
            || previous.completed != updated.completed
            || previous.progress != updated.progress
            || previous.sourceVideoURL != updated.sourceVideoURL
            || previous.sourceAudioURL != updated.sourceAudioURL
            || previous.automaticRetries != updated.automaticRetries
            || previous.retryNotBefore != updated.retryNotBefore
    }
}
