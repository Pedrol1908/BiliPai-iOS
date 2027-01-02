import Foundation

/// 上游 personal/PersonalCardVideoTransition.kt 的 Swift 对照：个人卡片视频转场（源锚点/根坐标测量、壳共享边界条件、封面解码尺寸、返回落地样式）。
struct PersonalCardVideoTransitionSpec: Equatable {
    var sourceRouteKey: String
    var usesShellSharedBounds: Bool
    var tracksSourceInRoot: Bool
    var capturesNativeSnapshot: Bool
    var landingStyle: String
}

func shouldUsePersonalCardShellSharedBounds(cardTransitionEnabled: Bool, hasSourceAnchor: Bool, isReturningToSameRoute: Bool) -> Bool {
    cardTransitionEnabled && hasSourceAnchor && isReturningToSameRoute
}

func resolvePersonalCardVideoTransitionSpec(cardTransitionEnabled: Bool, hasSourceAnchor: Bool, isReturningToSameRoute: Bool, landingStyle: String) -> PersonalCardVideoTransitionSpec {
    PersonalCardVideoTransitionSpec(sourceRouteKey: hasSourceAnchor ? "source" : "", usesShellSharedBounds: shouldUsePersonalCardShellSharedBounds(cardTransitionEnabled: cardTransitionEnabled, hasSourceAnchor: hasSourceAnchor, isReturningToSameRoute: isReturningToSameRoute), tracksSourceInRoot: hasSourceAnchor, capturesNativeSnapshot: cardTransitionEnabled, landingStyle: landingStyle)
}

func resolvePersonalCardCoverDecodeWidth(measuredWidthPx: Int, maxDecodeWidthPx: Int) -> Int {
    min(max(measuredWidthPx, 0), max(maxDecodeWidthPx, 0))
}