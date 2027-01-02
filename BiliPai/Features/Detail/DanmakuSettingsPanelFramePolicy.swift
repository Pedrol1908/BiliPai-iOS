import Foundation

/// 上游 video/ui/components/DanmakuSettingsPanelFrame.kt 的 Swift 对照：视频/直播共用弹幕面板外壳（12dp 圆角 + 玻璃圆角、宽度上限、低模糊预算强制降级、可点击消费）。
struct DanmakuSettingsPanelLayoutPolicy: Equatable {
    var maxWidthDp: Float = 360
    var cornerRadiusDp: Float = 12
    var horizontalPaddingDp: Float = 16
    var consumesClicks: Bool = true
    var supportsPreviewAndSaveCallbacks: Bool = true
}

struct DanmakuSettingsPanelFrameSpec: Equatable {
    var layout: DanmakuSettingsPanelLayoutPolicy
    var usesGlassCorners: Bool
    var lowBlurBudgetForced: Bool
    var backdropRecordingAllowed: Bool
    var shapeCornerRadiusDp: Float = 12
}

func resolveDanmakuSettingsPanelFrameSpec(layout: DanmakuSettingsPanelLayoutPolicy? = nil, glassSurfaceAvailable: Bool, lowBlurBudgetForced: Bool, chromeBackdropRecordingAllowed: Bool) -> DanmakuSettingsPanelFrameSpec {
    DanmakuSettingsPanelFrameSpec(layout: layout ?? DanmakuSettingsPanelLayoutPolicy(), usesGlassCorners: glassSurfaceAvailable, lowBlurBudgetForced: lowBlurBudgetForced, backdropRecordingAllowed: chromeBackdropRecordingAllowed)
}

func shouldForceLowBlurBudgetForDanmakuPanel(_ lowBlurBudgetForced: Bool) -> Bool { lowBlurBudgetForced }