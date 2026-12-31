import Foundation

/// 上游 HomeCoverPrefetchLedger.kt 的 Swift 对照：容量 256 的封面预取 LRU 记录（命中会刷新访问顺序）。
final class HomeCoverPrefetchLedger {
    static let defaultCapacity = 256
    private let capacity: Int
    private var entries: [String: Bool] = [:]
    private var order: [String] = []

    init(capacity: Int = defaultCapacity) {
        self.capacity = max(capacity, 0)
    }

    var size: Int { entries.count }

    func isPrefetched(cacheKey: String) -> Bool {
        guard entries[cacheKey] != nil else { return false }
        order.removeAll { $0 == cacheKey }
        order.append(cacheKey)
        return true
    }

    func recordPrefetched(cacheKey: String) {
        if capacity <= 0 { return }
        entries[cacheKey] = true
        order.removeAll { $0 == cacheKey }
        order.append(cacheKey)
        while order.count > capacity {
            let oldest = order.removeFirst()
            entries.removeValue(forKey: oldest)
        }
    }
}