import Foundation

/// 上游 settings/ui/SettingsPinnedChromeLayout.kt 的 Swift 对照：顶部固定区与列表分层；留白参与列表滚动，视口仍覆盖顶部供模糊采样。
struct SettingsPinnedChromeLayoutResult: Equatable {
    var chromeHeight: Float
    var contentTopPadding: Float
    var contentWidth: Float
    var contentHeight: Float
    var chromePlacedAboveContent: Bool = true
}

func resolveSettingsPinnedChromeLayout(chromeHeight: Float, contentWidth: Float, contentHeight: Float) -> SettingsPinnedChromeLayoutResult {
    let safeChromeHeight = max(chromeHeight, 0)
    return SettingsPinnedChromeLayoutResult(chromeHeight: safeChromeHeight, contentTopPadding: safeChromeHeight, contentWidth: max(contentWidth, 0), contentHeight: max(contentHeight, 0))
}

/// 列表内容顶部 padding 等于固定区高度；固定区不限制最小高度测量。
func resolveSettingsPinnedChromeTopPadding(_ chromeHeight: Float) -> Float { max(chromeHeight, 0) }
func shouldSettingsPinnedChromeCoverViewport() -> Bool { true }