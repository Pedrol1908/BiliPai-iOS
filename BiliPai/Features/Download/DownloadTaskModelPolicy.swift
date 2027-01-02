import Foundation

/// 上游 download/DownloadTask.kt 的 Swift 对照：下载任务生命周期状态（排队/等待/下载/合并/完成/失败/暂停）、选项默认值与进度/状态迁移。
enum DownloadTaskLifecycleStatus: String, CaseIterable, Equatable {
    case queued = "QUEUED", pending = "PENDING", downloading = "DOWNLOADING", merging = "MERGING", completed = "COMPLETED", failed = "FAILED", paused = "PAUSED"

    var isTerminal: Bool { self == .completed || self == .failed }
    var isActive: Bool { self == .downloading || self == .merging }
}

struct DownloadOptionFlags: Equatable {
    var includeDanmaku: Bool = true
    var includeSubtitle: Bool = true
}

func resolveDownloadTaskProgress(downloadedBytes: Int64, totalBytes: Int64) -> Double {
    guard totalBytes > 0 else { return 0 }
    let ratio = Double(downloadedBytes) / Double(totalBytes)
    return min(max(ratio, 0), 1)
}

func resolveDownloadLifecycleTransition(from current: DownloadTaskLifecycleStatus, to next: DownloadTaskLifecycleStatus) -> Bool {
    switch (current, next) {
    case (.completed, _), (.failed, _): return false
    case (.paused, .downloading), (.downloading, .paused): return true
    case (.queued, .pending), (.queued, .downloading), (.pending, .downloading): return true
    case (.downloading, .merging), (.merging, .completed): return true
    case (.downloading, .failed), (.pending, .failed), (.merging, .failed): return true
    case (.downloading, .pending), (.merging, .downloading): return true
    default: return false
    }
}

func shouldStartMergeAfterAssetsCompleted(videoCompleted: Bool, audioCompleted: Bool) -> Bool { videoCompleted && audioCompleted }