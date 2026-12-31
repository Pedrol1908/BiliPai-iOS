import Foundation

/// 上游 HomePublishTimePrefetchPolicy.kt 的 Swift 对照：预取视口相邻一行发布时间范围与去重记忆。
enum HomePublishTimePrefetchPolicy {
    static let prefetchRows = 1

    static func resolveRange(visibleRange: ClosedRange<Int>?, totalCount: Int, columns: Int, backward: Bool) -> ClosedRange<Int>? {
        guard let visibleRange, totalCount > 0 else { return nil }
        let lastIndex = totalCount - 1
        let first = min(max(visibleRange.lowerBound, 0), lastIndex)
        let last = min(max(visibleRange.upperBound, first), lastIndex)
        let rowSize = max(columns, 1) * prefetchRows
        if backward {
            let start = max(first - rowSize, 0)
            return start < first ? start...(first - 1) : nil
        }
        let end = min(last + rowSize, lastIndex)
        return end > last ? (last + 1)...end : nil
    }

    static func publishTimePrefetchKey(accountMid: Int64?, generation: Int64, bvid: String, aid: Int64) -> String {
        let mid = accountMid.map(String.init) ?? "-1"
        return "\(mid):\(generation):\(bvid.trimmingCharacters(in: .whitespacesAndNewlines)):\(aid)"
    }
}

final class HomePublishTimePrefetchMemory {
    static let shared = HomePublishTimePrefetchMemory()
    private let maxAttempts = 512
    private let lock = NSLock()
    private var attempted = Set<String>()
    private var order: [String] = []
    private init() {}

    func shouldPrefetch(key: String) -> Bool {
        lock.lock(); defer { lock.unlock() }
        return !attempted.contains(key)
    }

    func markPrefetched(key: String) {
        lock.lock(); defer { lock.unlock() }
        if attempted.insert(key).inserted { order.append(key) }
        while order.count > maxAttempts { let oldest = order.removeFirst(); attempted.remove(oldest) }
    }
}