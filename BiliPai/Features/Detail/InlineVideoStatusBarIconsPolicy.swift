import Foundation

/// 上游 video/ui/overlay/InlineVideoStatusBarIcons.kt 的 Swift 对照：内联视频状态栏图标明暗（0.34 遮罩透明度；按环境帧/封面条带亮度判定；180ms 稳定防抖）。
let INLINE_STATUS_BAR_SCRIM_ALPHA: Float = 0.34
let INLINE_STATUS_BAR_ICON_SETTLE_MS: Int64 = 180

func resolveInlineStatusBarDarkIcons(luminance: Float) -> Bool { luminance > 0.5 }

func resolveInlineStatusBarToneSource(hasAmbientFrame: Bool, hasCover: Bool, stripHeightToWidth: Float) -> String {
    if stripHeightToWidth <= 0 { return hasCover ? "COVER" : "NONE" }
    if hasAmbientFrame { return "AMBIENT_FRAME" }
    return hasCover ? "COVER" : "NONE"
}

func resolveInlineStatusBarScrimAlpha() -> Float { INLINE_STATUS_BAR_SCRIM_ALPHA }
func shouldDebounceInlineStatusBarIconTone() -> Bool { true }