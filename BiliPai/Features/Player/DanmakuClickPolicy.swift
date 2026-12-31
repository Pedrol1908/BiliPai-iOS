import Foundation

/// 上游 DanmakuClickPolicy.kt 的 Swift 对照：活动弹幕数量上限内才同步命中测试。
enum DanmakuClickPolicy {
    static let maxSynchronousDanmakuClickItems = 8_000
    static func shouldPerformDanmakuClickHitTest(activeItemCount: Int) -> Bool {
        activeItemCount >= 0 && activeItemCount <= maxSynchronousDanmakuClickItems
    }
}