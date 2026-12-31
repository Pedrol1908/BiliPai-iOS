import Foundation

/// 上游 DynamicLikeCountPolicy.kt 的 Swift 对照：点赞请求门控、点赞状态解析与本地计数增减。
final class DynamicLikeRequestGate {
    private let lock = NSLock()
    private var activeDynamicIds = Set<String>()

    func tryAcquire(_ dynamicId: String) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return activeDynamicIds.insert(dynamicId).inserted
    }

    func release(_ dynamicId: String) {
        lock.lock()
        activeDynamicIds.remove(dynamicId)
        lock.unlock()
    }
}

enum DynamicLikeCountPolicy {
    static func resolveDynamicLikeState(localOverride: Bool?, localLiked: Bool, serverLiked: Bool?) -> Bool {
        if let override = localOverride { return override }
        return localLiked || serverLiked == true
    }

    static func applyDynamicLikeCountChange(items: [DynamicItem], dynamicId: String, toLiked: Bool) -> [DynamicItem] {
        items.map { item in
            if item.id_str != dynamicId { return item }
            var updated = item
            var stat = item.modules.module_stat ?? DynamicStatModule()
            let current = stat.like.count
            let next = toLiked ? current + 1 : max(0, current - 1)
            stat.like.count = next
            stat.like.status = toLiked
            updated.modules.module_stat = stat
            return updated
        }
    }
}