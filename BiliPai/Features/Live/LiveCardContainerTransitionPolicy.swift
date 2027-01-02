import Foundation

/// 上游 live/LiveCardContainerTransition.kt 的 Swift 对照：直播卡容器转场（启用条件、切换前捕获图层、释放后清理图层、超时回退与伴生修饰）。
struct LiveCardContainerTransitionSpec: Equatable {
    var enabled: Bool
    var capturesLayerBeforeNavigation: Bool = true
    var clearsLayerOnRelease: Bool = true
    var companionTransitionEnabled: Bool
    var badgeTransitionEnabled: Bool
    var timeoutMs: Int64 = 350
}

func resolveLiveCardContainerTransitionSpec(cardTransitionEnabled: Bool, isActiveContainer: Bool, hasCompanionView: Bool, hasBadgeView: Bool) -> LiveCardContainerTransitionSpec {
    let enabled = cardTransitionEnabled && !isActiveContainer
    return LiveCardContainerTransitionSpec(enabled: enabled, companionTransitionEnabled: enabled && hasCompanionView, badgeTransitionEnabled: enabled && hasBadgeView)
}

func shouldClearLiveTransitionLayerOnDispose(layerReleased: Bool) -> Bool { !layerReleased }
func resolveLiveCardTransitionTimeoutOutcome(timedOut: Bool, layerCaptured: Bool) -> String {
    if layerCaptured { return "CAPTURED" }
    return timedOut ? "FALLBACK" : "CANCELLED"
}