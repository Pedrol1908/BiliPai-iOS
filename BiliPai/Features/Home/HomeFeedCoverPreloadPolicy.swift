import Foundation

/// 上游 home/HomeFeedCoverPreload.kt 的 Swift 对照：首页封面预加载（仅活跃页面预取后续项、高优先级动作锁定、预取数量与离开取消）。
struct HomeFeedCoverPreloadSpec: Equatable {
    var enabled: Bool
    var preloadCount: Int
    var urls: [String]
    var usesHighPriorityLock: Bool = true
    var cancelsWhenInactive: Bool = true
    var warmsTintPalette: Bool = true
}

func resolveHomeFeedCoverPreloadSpec(active: Bool, motionLocked: Bool, visibleIndices: [Int], items: [String], preloadCount: Int = 6) -> HomeFeedCoverPreloadSpec {
    guard active, !motionLocked, let first = visibleIndices.min() else {
        return HomeFeedCoverPreloadSpec(enabled: false, preloadCount: 0, urls: [])
    }
    let start = max(first, 0)
    let end = min(start + max(preloadCount, 0), items.count)
    let urls = start < end ? Array(items[start..<end]) : []
    return HomeFeedCoverPreloadSpec(enabled: !urls.isEmpty, preloadCount: urls.count, urls: urls)
}

func shouldPauseHomeCoverPreload(isScrolling: Bool) -> Bool { isScrolling }