import Foundation

/// 上游 home/HomeHeaderScrollState.kt 的 Swift 对照：首页顶栏偏移/折叠状态所有者、回顶锁与回顶跟手揭示进度。
struct HomeHeaderFollowReturnProgress: Equatable {
    let offsetPx: Float
    let returnTabRevealFraction: Float?
}

func resolveHomeHeaderFollowReturnProgress(startingOffsetPx: Float, revealTabs: Bool, remainingScrollPx: Int, initialRevealDistancePx: Int) -> HomeHeaderFollowReturnProgress {
    let distance = max(initialRevealDistancePx, 1)
    let progress = min(max(1 - Float(remainingScrollPx) / Float(distance), 0), 1)
    return HomeHeaderFollowReturnProgress(offsetPx: startingOffsetPx * (1 - progress), returnTabRevealFraction: revealTabs ? progress : nil)
}

final class HomeHeaderScrollState {
    var offsetPx: Float = 0
    var tabsCollapsed: Bool = false
    private(set) var revealLocked: Bool = false
    private(set) var returnTabRevealFraction: Float? = nil

    var isSettling: Bool { revealLocked }

    func setOffsetImmediately(_ value: Float) {
        offsetPx = value
    }

    func reveal() {
        tabsCollapsed = false
        setOffsetImmediately(0)
        returnTabRevealFraction = nil
    }

    func beginScrollToTopLock() -> Bool {
        if revealLocked { return false }
        revealLocked = true
        return true
    }

    func finishScrollToTopLock() {
        returnTabRevealFraction = nil
        revealLocked = false
    }

    func applyFollowReturnProgress(startingOffsetPx: Float, revealTabs: Bool, remainingScrollPx: Int, initialRevealDistancePx: Int) {
        let progress = resolveHomeHeaderFollowReturnProgress(startingOffsetPx: startingOffsetPx, revealTabs: revealTabs, remainingScrollPx: remainingScrollPx, initialRevealDistancePx: initialRevealDistancePx)
        offsetPx = progress.offsetPx
        returnTabRevealFraction = progress.returnTabRevealFraction
    }
}