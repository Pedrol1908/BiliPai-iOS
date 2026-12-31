import Foundation

/// 上游 HomeScrollOffsetPolicy.kt 的 Swift 对照：累计首页全局滚动偏移，忽略过小增量。
enum HomeScrollOffsetPolicy {
    static func resolveNextHomeGlobalScrollOffset(currentOffset: Float, scrollDeltaY: Float, liquidGlassEnabled: Bool, minUpdateDeltaPx: Float = 0.5) -> Float? {
        if abs(scrollDeltaY) < minUpdateDeltaPx { return nil }
        return currentOffset - scrollDeltaY
    }
}