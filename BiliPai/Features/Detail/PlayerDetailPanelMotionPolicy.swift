import Foundation

/// 上游 video/ui/components/PlayerDetailPanelMotion.kt 的 Swift 对照：详情面板拖拽与返回手势（拖拽进度映射、预测性返回兼容、键盘返回事件拦截、动效开关、语义清理）。
struct PlayerDetailPanelMotionSpec: Equatable {
    var panelHeightPx: Float
    var dragOffsetPx: Float
    var dragProgress: Float
    var dismissThreshold: Float = 0.35
    var interceptsBackKey: Bool
    var clearsSemanticsDuringDrag: Bool = true
    var animatesMotion: Bool
}

func resolvePlayerDetailPanelMotionSpec(panelHeightPx: Float, dragOffsetPx: Float, componentMotionEnabled: Bool, predictiveBackEnabled: Bool) -> PlayerDetailPanelMotionSpec {
    let height = max(panelHeightPx, 1)
    let offset = max(dragOffsetPx, 0)
    return PlayerDetailPanelMotionSpec(panelHeightPx: height, dragOffsetPx: offset, dragProgress: min(offset / height, 1), interceptsBackKey: !predictiveBackEnabled, animatesMotion: componentMotionEnabled)
}

func shouldDismissPlayerDetailPanelOnRelease(progress: Float, velocityPx: Float, minVelocity: Float = 800) -> Bool {
    progress >= 0.35 || velocityPx >= max(minVelocity, 0)
}

func shouldRespectPredictiveBackForPlayerDetailPanel() -> Bool { true }