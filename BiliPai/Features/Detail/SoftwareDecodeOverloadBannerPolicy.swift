import Foundation

/// 上游 video/ui/overlay/SoftwareDecodeOverloadBanner.kt 的 Swift 对照：软解过载提示条（显示条件、建议降级画质/切硬解、关闭、最大宽度与自动隐藏）。
struct SoftwareDecodeOverloadBannerSpec: Equatable {
    var visible: Bool
    var message: String
    var canDismiss: Bool = true
    var canSuggestLowerQuality: Bool
    var canSuggestHardwareDecode: Bool
    var maxWidthDp: Float = 360
    var autoHideMillis: Int64 = 6000
}

func resolveSoftwareDecodeOverloadBannerSpec(overloadDetected: Bool, dismissed: Bool, hasHigherQuality: Bool) -> SoftwareDecodeOverloadBannerSpec {
    let visible = overloadDetected && !dismissed
    return SoftwareDecodeOverloadBannerSpec(visible: visible, message: "软解负载较高，可能影响播放流畅度", canSuggestLowerQuality: visible && hasHigherQuality, canSuggestHardwareDecode: visible)
}

func shouldAutoDismissSoftwareDecodeBanner(elapsedMs: Int64, autoHideMillis: Int64 = 6000) -> Bool { elapsedMs >= autoHideMillis }