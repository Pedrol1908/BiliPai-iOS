import Foundation

/// 上游 DownloadProgressUpdateGate.kt 的 Swift 对照：
/// 保证并行回调中的进度单调递增，并按最小间隔节流 UI 更新。
final class DownloadProgressUpdateGate {
    private let nowMs: () -> Double
    private let intervalMs: Double
    private let lock = NSLock()
    private var hasEmitted = false
    private var lastUpdateMs: Double = 0
    private var lastDownloadedBytes: Int64 = -1
    private var lastTotalBytes: Int64 = -1

    init(nowMs: @escaping () -> Double = { Date().timeIntervalSince1970 * 1000 }, intervalMs: Double = 200) {
        self.nowMs = nowMs
        self.intervalMs = max(0, intervalMs)
    }

    func emit(downloadedBytes: Int64, totalBytes: Int64, onProgress: (Int64, Int64) -> Void) {
        lock.lock()
        defer { lock.unlock() }
        let downloaded = max(lastDownloadedBytes, min(downloadedBytes, totalBytes))
        if downloaded == lastDownloadedBytes && totalBytes == lastTotalBytes { return }
        let now = nowMs()
        if hasEmitted && downloaded < totalBytes && now - lastUpdateMs < intervalMs { return }
        hasEmitted = true
        lastUpdateMs = now
        lastDownloadedBytes = downloaded
        lastTotalBytes = totalBytes
        onProgress(downloaded, totalBytes)
    }
}
