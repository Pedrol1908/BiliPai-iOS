import Foundation

/// 上游 video/ui/overlay/LandscapeDanmakuInput.kt 的 Swift 对照：横屏弹幕输入框（卡片容器裁切、白色 15% 底、最小高度 48dp、占位文案）。
struct LandscapeDanmakuInputSpec: Equatable {
    var minHeightDp: Float = 48
    var backgroundColorWhiteAlpha: Float = 0.15
    var containerLevel: String = "Card"
    var placeholderDefault: String = "发个友善的弹幕见证当下"
    var clickableToSend: Bool = true
}

func resolveLandscapeDanmakuInputSpec(placeholder: String? = nil) -> LandscapeDanmakuInputSpec {
    var spec = LandscapeDanmakuInputSpec()
    if let placeholder = placeholder?.trimmingCharacters(in: .whitespacesAndNewlines), !placeholder.isEmpty { spec.placeholderDefault = placeholder }
    return spec
}

func shouldOpenDanmakuSendPanelOnTap() -> Bool { true }