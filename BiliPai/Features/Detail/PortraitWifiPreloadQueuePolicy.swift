import Foundation

/// 上游 video/ui/pager/PortraitWifiPreloadQueue.kt 的 Swift 对照：竖屏仅 Wi-Fi 预加载队列（仅非计费 Wi-Fi 触发、预取下一批 page 数量、离页/省流取消、并发上限）。
struct PortraitWifiPreloadQueueSpec: Equatable {
    var enabled: Bool
    var maxPreloadItems: Int
    var maxConcurrent: Int = 2
    var onlyUnmeteredWifi: Bool = true
    var cancelsWhenLeftPage: Bool = true
    var usesCacheKeys: Bool = true
}

func resolvePortraitWifiPreloadQueueSpec(isWifi: Bool, isMetered: Bool, dataSaverEnabled: Bool, dataSaverAllowsPreload: Bool, currentIndex: Int, totalCount: Int, preloadCount: Int = 2) -> PortraitWifiPreloadQueueSpec {
    let networkAllowed = isWifi && !isMetered && (!dataSaverEnabled || dataSaverAllowsPreload)
    let remaining = max(totalCount - currentIndex - 1, 0)
    return PortraitWifiPreloadQueueSpec(enabled: networkAllowed && remaining > 0, maxPreloadItems: min(max(preloadCount, 0), remaining))
}

func resolvePortraitWifiPreloadIndices(currentIndex: Int, totalCount: Int, maxItems: Int) -> [Int] {
    guard maxItems > 0, currentIndex >= 0, currentIndex < totalCount else { return [] }
    let upper = min(currentIndex + maxItems, totalCount - 1)
    if upper <= currentIndex { return [] }
    return Array((currentIndex + 1)...upper)
}

func shouldPropagatePortraitPreloadCancellation() -> Bool { true }