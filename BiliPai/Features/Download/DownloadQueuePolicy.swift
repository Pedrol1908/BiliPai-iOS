import Foundation

/// 上游 DownloadQueuePolicy.kt 的 Swift 对照：活动任务判定、队列挑选、过期地址刷新与限速计算。
enum DownloadQueuePolicy {
    static let maxConcurrentDownloads = 2
    static let staleURLRefreshThreshold: TimeInterval = 30 * 60

    static func isActive(_ status: DownloadStatus) -> Bool {
        status == .downloading
    }

    static func resolveNextQueuedDownloadIDs(
        records: [DownloadRecord],
        maxConcurrent: Int = maxConcurrentDownloads,
        now: Date = Date()
    ) -> [String] {
        let activeCount = records.filter { $0.status == DownloadStatus.downloading.rawValue }.count
        let slots = max(maxConcurrent - activeCount, 0)
        guard slots > 0 else { return [] }
        return records
            .filter { record in
                record.status == DownloadStatus.queued.rawValue
                    && (record.retryNotBefore ?? .distantPast) <= now
            }
            .sorted { lhs, rhs in
                if lhs.createdAt != rhs.createdAt { return lhs.createdAt < rhs.createdAt }
                return lhs.id < rhs.id
            }
            .prefix(slots)
            .map { $0.id }
    }

    /// 任务创建后超过 30 分钟，执行前需要刷新一次 DASH 播放地址。
    static func shouldRefreshStaleDownloadURLs(
        createdAt: Date,
        now: Date = Date(),
        threshold: TimeInterval = staleURLRefreshThreshold
    ) -> Bool {
        let age = now.timeIntervalSince(createdAt)
        return age > 0 && age >= threshold
    }

    static func computeDownloadThrottlePauseMillis(
        bytesRead: Int,
        bytesPerSecLimit: Int64,
        nowNanos: Int64,
        nextSlotNanos: inout Int64
    ) -> Int64 {
        guard bytesRead > 0, bytesPerSecLimit > 0 else { return 0 }
        let transferNanos = max((Int64(bytesRead) * 1_000_000_000) / bytesPerSecLimit, 1)
        let baseSlot = max(nextSlotNanos, nowNanos - 250_000_000)
        let targetSlot = baseSlot + transferNanos
        nextSlotNanos = targetSlot
        return max((targetSlot - nowNanos) / 1_000_000, 0)
    }
}
