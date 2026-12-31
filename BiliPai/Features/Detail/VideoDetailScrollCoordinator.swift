import Foundation

/// 上游 VideoDetailScrollCoordinator.kt 的 Swift 对照：详情页上滑折叠/下滑展开、进度、松手吸附与点击/滚动门控。
struct VideoDetailScrollUpdate: Equatable {
    let nextOffsetPx: Float
    let consumedDeltaPx: Float
}

enum PortraitPlayerCollapseRule: Equatable {
    case paused, expanded, collapsed
}

struct PortraitPlayerCollapseMode: Equatable {
    var portrait: PortraitPlayerCollapseRule = .expanded
    var landscape: PortraitPlayerCollapseRule = .expanded
}

enum VideoDetailScrollCoordinator {
    private static func reduceVideoDetailScrollOffset(currentOffsetPx: Float, deltaPx: Float, minOffsetPx: Float, minUpdateDeltaPx: Float) -> VideoDetailScrollUpdate? {
        if abs(deltaPx) < minUpdateDeltaPx { return nil }
        let nextOffset = min(max(currentOffsetPx + deltaPx, minOffsetPx), 0)
        let consumedDelta = nextOffset - currentOffsetPx
        if abs(consumedDelta) < minUpdateDeltaPx { return nil }
        return VideoDetailScrollUpdate(nextOffsetPx: nextOffset, consumedDeltaPx: consumedDelta)
    }

    static func reduceVideoDetailPreScroll(currentOffsetPx: Float, deltaPx: Float, minOffsetPx: Float, inlinePortraitScrollEnabled: Bool, isPortraitFullscreen: Bool, layoutAlreadyCollapsed: Bool = false, minUpdateDeltaPx: Float = 0.75) -> VideoDetailScrollUpdate? {
        if !inlinePortraitScrollEnabled || isPortraitFullscreen || layoutAlreadyCollapsed || deltaPx >= 0 { return nil }
        return reduceVideoDetailScrollOffset(currentOffsetPx: currentOffsetPx, deltaPx: deltaPx, minOffsetPx: minOffsetPx, minUpdateDeltaPx: minUpdateDeltaPx)
    }

    static func reduceVideoDetailPostScroll(currentOffsetPx: Float, deltaPx: Float, minOffsetPx: Float, inlinePortraitScrollEnabled: Bool, isPortraitFullscreen: Bool, layoutAlreadyCollapsed: Bool = false, minUpdateDeltaPx: Float = 0.75) -> VideoDetailScrollUpdate? {
        if !inlinePortraitScrollEnabled || isPortraitFullscreen || layoutAlreadyCollapsed || deltaPx <= 0 { return nil }
        return reduceVideoDetailScrollOffset(currentOffsetPx: currentOffsetPx, deltaPx: deltaPx, minOffsetPx: minOffsetPx, minUpdateDeltaPx: minUpdateDeltaPx)
    }

    static func shouldSkipGesturePlayerCollapseForLayout(compactForIntroScroll: Bool, compactForCommentTab: Bool, hidePausedPlayerForComments: Bool = false, restoreRequested: Bool = false) -> Bool {
        compactForCommentTab && !hidePausedPlayerForComments && !restoreRequested
    }

    static func shouldTrackVideoDetailCollapseMotion(inlinePortraitScrollEnabled: Bool, previousOffsetPx: Float, currentOffsetPx: Float, minMovementPx: Float = 0.75) -> Bool {
        inlinePortraitScrollEnabled && previousOffsetPx.isFinite && currentOffsetPx.isFinite && abs(currentOffsetPx - previousOffsetPx) >= minMovementPx
    }

    static func resolveVideoDetailCollapseProgress(playerHeightOffsetPx: Float, collapseRangePx: Float, isPortraitFullscreen: Bool) -> Float {
        if isPortraitFullscreen || collapseRangePx <= 0 { return 0 }
        let effectiveOffset = min(playerHeightOffsetPx, 0)
        return min(max(abs(effectiveOffset) / collapseRangePx, 0), 1)
    }

    static func playerCollapseSettleTarget(offsetPx: Float, rangePx: Float, velocityPxPerSecond: Float, flingThresholdPxPerSecond: Float) -> Float? {
        if rangePx <= 0 || offsetPx >= 0 || offsetPx <= -rangePx { return nil }
        if velocityPxPerSecond <= -flingThresholdPxPerSecond { return -rangePx }
        if velocityPxPerSecond >= flingThresholdPxPerSecond { return 0 }
        return offsetPx <= -rangePx / 2 ? -rangePx : 0
    }

    static func shouldSnapPlayerCollapseOnRelease(collapseMode: PortraitPlayerCollapseMode, usesTallRule: Bool) -> Bool {
        let rule = usesTallRule ? collapseMode.portrait : collapseMode.landscape
        return rule != .paused
    }
}