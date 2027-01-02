import Foundation

/// 上游 comment/dualengine/DualEngineModelStore.kt 的 Swift 对照：双引擎模型包存储（MISSING/DOWNLOADING/READY/FAILED 状态、下载进度、来源切换、ZIP 校验与互斥写入）。
enum DualEngineDownloadState: String, Equatable { case missing = "MISSING", downloading = "DOWNLOADING", ready = "READY", failed = "FAILED" }

struct DualEngineModelStatusSpec: Equatable {
    var state: DualEngineDownloadState
    var progress: Float
    var downloadedBytes: Int64
    var totalBytes: Int64
    var source: String
    var errorMessage: String?
}

func resolveDualEngineModelStatusSpec(state: DualEngineDownloadState, downloadedBytes: Int64, totalBytes: Int64, source: String, errorMessage: String?) -> DualEngineModelStatusSpec {
    let total = max(totalBytes, 0)
    let downloaded = max(downloadedBytes, 0)
    let progress: Float = total > 0 ? Float(min(max(Double(downloaded) / Double(total), 0), 1)) : 0
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return DualEngineModelStatusSpec(state: state, progress: progress, downloadedBytes: downloaded, totalBytes: total, source: source, errorMessage: trimmed.isEmpty ? nil : trimmed)
}

func shouldStartDualEngineModelDownload(state: DualEngineDownloadState) -> Bool { state == .missing || state == .failed }
func resolveDualEngineDownloadSourceIndex(current: Int, availableCount: Int) -> Int {
    guard availableCount > 0 else { return 0 }
    return (min(max(current, 0), availableCount - 1) + 1) % availableCount
}

func shouldPropagateDualEngineDownloadCancellation() -> Bool { true }