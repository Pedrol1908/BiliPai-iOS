import Foundation

/// 上游 plugin/EyeProtectionOverlay.kt 的 Swift 对照：护眼遮罩（插件未注册或未启用且非设置预览直接不渲染；播放中且开启播放削弱且非预览时叠加 weakening；非夜间且非预览时 dim/warm 归零；420ms 插值；alpha>0.004 才绘制；暖色竖向渐变 顶部 warm*1.12 上限 0.38、45% 处 warm、底部 warm*0.72；休息提醒弹层 56dp 图标底/28dp 图标/0.14 强调色底/6dp tonalElevation 与紧凑次按钮布局）。
let EYE_PROTECTION_ANIMATION_MS = 420
let EYE_PROTECTION_DRAW_THRESHOLD: Float = 0.004
let EYE_PROTECTION_WARM_TOP_MULTIPLIER: Float = 1.12
let EYE_PROTECTION_WARM_TOP_CAP: Float = 0.38
let EYE_PROTECTION_WARM_MID_STOP: Float = 0.45
let EYE_PROTECTION_WARM_BOTTOM_MULTIPLIER: Float = 0.72
let EYE_PROTECTION_DIALOG_ICON_BOX_DP: Float = 56
let EYE_PROTECTION_DIALOG_ICON_DP: Float = 28
let EYE_PROTECTION_DIALOG_ICON_TINT_ALPHA: Float = 0.14
let EYE_PROTECTION_DIALOG_TONAL_ELEVATION_DP: Float = 6
let EYE_PROTECTION_USAGE_TEXT_RESOURCE = "w15_eye_used_fmt"
let EYE_PROTECTION_RESTED_ACTION_RESOURCE = "w15_eye_rested"

struct EyeOverlayPaintSpec: Equatable {
    var dimAlpha: Float = 0
    var warmAlpha: Float = 0
    var warmColor: UInt32 = 0
}

struct EyeProtectionInputsSpec: Equatable {
    var pluginRegistered: Bool = true
    var pluginEnabled: Bool = true
    var settingsPreviewEnabled: Bool = false
    var isNightModeActive: Bool = false
    var playbackActive: Bool = false
    var weakenDuringPlayback: Bool = false
}

func shouldRenderEyeProtectionOverlaySpec(_ input: EyeProtectionInputsSpec) -> Bool {
    guard input.pluginRegistered else { return false }
    return input.pluginEnabled || input.settingsPreviewEnabled
}

func shouldWeakenEyeOverlayDuringPlaybackSpec(_ input: EyeProtectionInputsSpec) -> Bool {
    input.playbackActive && input.weakenDuringPlayback && !input.settingsPreviewEnabled
}

func shouldZeroEyeOverlaySpec(_ input: EyeProtectionInputsSpec) -> Bool {
    !input.isNightModeActive && !input.settingsPreviewEnabled
}

func shouldDrawEyeOverlayLayerSpec(alpha: Float) -> Bool {
    alpha > EYE_PROTECTION_DRAW_THRESHOLD
}

func resolveEyeOverlayGradientAlphasSpec(warm: Float) -> (top: Float, middle: Float, bottom: Float) {
    (min(warm * EYE_PROTECTION_WARM_TOP_MULTIPLIER, EYE_PROTECTION_WARM_TOP_CAP), warm, warm * EYE_PROTECTION_WARM_BOTTOM_MULTIPLIER)
}

func resolveEyeProtectionDialogIconTintAlphaSpec() -> Float {
    EYE_PROTECTION_DIALOG_ICON_TINT_ALPHA
}