import Foundation

/// 上游 video/ui/components/TwoFingerSpeedFeedbackOverlay.kt 的 Swift 对照：双指倍速手势反馈浮层（显示目标倍速、快进/快退方向、缩放淡入淡出、玻璃圆角与最大宽度）。
struct TwoFingerSpeedFeedbackOverlaySpec: Equatable {
    var visible: Bool
    var targetSpeed: Float
    var isFastForward: Bool
    var speedLabel: String
    var glassCorners: Bool = true
    var scalesOnAppear: Bool = true
    var fadesOnAppear: Bool = true
    var maxWidthDp: Float = 220
}

func resolveTwoFingerSpeedFeedbackOverlaySpec(visible: Bool, targetSpeed: Float) -> TwoFingerSpeedFeedbackOverlaySpec {
    let speed = max(targetSpeed, 0.25)
    let label: String
    if abs(speed - speed.rounded()) < 0.01 { label = String(format: "%.0fx", speed) } else { label = String(format: "%.1fx", speed) }
    return TwoFingerSpeedFeedbackOverlaySpec(visible: visible, targetSpeed: speed, isFastForward: speed >= 1, speedLabel: label)
}

func shouldAnimateTwoFingerSpeedOverlay(componentMotionEnabled: Bool, reduceMotion: Bool) -> Bool { componentMotionEnabled && !reduceMotion }