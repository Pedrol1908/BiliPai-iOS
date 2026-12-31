import Foundation

/// 上游 DynamicForwardCountPolicy.kt 的 Swift 对照：转发确认后本地乐观 +1。
enum DynamicForwardCountPolicy {
    static func applyDynamicForwardCountIncrement(items: [DynamicItem], dynamicId: String) -> [DynamicItem] {
        items.map { item in
            if item.id_str != dynamicId { return item }
            var updated = item
            var stat = item.modules.module_stat ?? DynamicStatModule()
            stat.forward.count += 1
            updated.modules.module_stat = stat
            return updated
        }
    }
}