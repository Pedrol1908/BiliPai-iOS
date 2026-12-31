import Foundation

/// 上游 HomeVisibleItemKeyCache.kt 的 Swift 对照：复用未变化的可见项 key 集合。
final class HomeVisibleItemKeyCache {
    private var cachedKeys: Set<AnyHashable> = []

    func keys<T>(items: [T], keyOf: (T) -> AnyHashable) -> Set<AnyHashable> {
        let previous = cachedKeys
        if items.count == previous.count {
            var unchanged = true
            for index in items.indices {
                if !previous.contains(keyOf(items[index])) {
                    unchanged = false
                    break
                }
            }
            if unchanged { return previous }
        }
        var updated = Set<AnyHashable>()
        updated.reserveCapacity(items.count)
        for index in items.indices { updated.insert(keyOf(items[index])) }
        cachedKeys = updated
        return updated
    }
}
