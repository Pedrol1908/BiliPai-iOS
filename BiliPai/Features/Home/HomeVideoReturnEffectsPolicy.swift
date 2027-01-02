import Foundation

/// 上游 home/HomeVideoReturnEffects.kt 的 Swift 对照：首页视频返回效果（页面在屏 + RESUMED + 窗口聚焦才算源可见；仅保留卡片进场保护窗与结束通知；快速返回不重复播放）。
struct HomeVideoReturnEffectsSpec: Equatable {
    var sourceVisible: Bool
    var isReturningFromVideoDetail: Bool
    var isQuickReturningFromVideoDetail: Bool
    var suppressesReturnAnimation: Bool
    var showsCardEnterProtectionWindow: Bool
    var consumesReturnAnimation: Bool
}

func resolveHomeVideoReturnEffectsSpec(pageOnScreen: Bool, lifecycleResumed: Bool, windowFocused: Bool, isReturningFromVideoDetail: Bool, returnAnimationSuppressionDurationMs: Int64, cardTransitionEnabled: Bool, isQuickReturningFromVideoDetail: Bool, isTabletLayout: Bool, cardAnimationEnabled: Bool) -> HomeVideoReturnEffectsSpec {
    let sourceVisible = pageOnScreen && lifecycleResumed && windowFocused
    let quick = isQuickReturningFromVideoDetail && isReturningFromVideoDetail
    let canAnimate = cardTransitionEnabled && cardAnimationEnabled && !isTabletLayout
    let suppresses = quick || !sourceVisible || returnAnimationSuppressionDurationMs > 0
    return HomeVideoReturnEffectsSpec(sourceVisible: sourceVisible, isReturningFromVideoDetail: isReturningFromVideoDetail, isQuickReturningFromVideoDetail: isQuickReturningFromVideoDetail, suppressesReturnAnimation: suppresses, showsCardEnterProtectionWindow: sourceVisible && canAnimate, consumesReturnAnimation: isReturningFromVideoDetail && !suppresses && canAnimate)
}

func shouldRestoreHomeInteractionImmediatelyOnReturn() -> Bool { true }