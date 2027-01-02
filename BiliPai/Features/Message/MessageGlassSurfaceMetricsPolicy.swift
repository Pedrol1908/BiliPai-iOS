import Foundation

/// 上游 message/MessageGlassSurface.kt 的 Swift 对照：消息玻璃气泡（动态着色与壁纸可见同时满足才走玻璃、y 分数位置/屏高钳制默认 0.5、2% 屏高量化阈值、暗亮主题 0.25/0.40 边框 alpha、0.5dp 边框宽度）。
let MESSAGE_GLASS_Y_FRACTION_DEFAULT: Float = 0.5
let MESSAGE_GLASS_Y_FRACTION_QUANTIZE_STEP: Float = 0.02
let MESSAGE_GLASS_BORDER_WIDTH_DP: Float = 0.5
let MESSAGE_GLASS_BORDER_ALPHA_DARK: Float = 0.25
let MESSAGE_GLASS_BORDER_ALPHA_LIGHT: Float = 0.40

func shouldDrawMessageGlassContainerSpec(dynamicTintEnabled: Bool, wallpaperVisible: Bool) -> Bool {
    dynamicTintEnabled && wallpaperVisible
}

func resolveMessageGlassYFractionSpec(positionY: Float, screenHeightPx: Float) -> Float {
    if screenHeightPx <= 0 { return MESSAGE_GLASS_Y_FRACTION_DEFAULT }
    return min(max(positionY / screenHeightPx, 0), 1)
}

func shouldUpdateMessageGlassYFractionSpec(current: Float, next: Float) -> Bool {
    abs(current - next) >= MESSAGE_GLASS_Y_FRACTION_QUANTIZE_STEP
}

func resolveMessageGlassBorderAlphaSpec(isDarkTheme: Bool) -> Float {
    isDarkTheme ? MESSAGE_GLASS_BORDER_ALPHA_DARK : MESSAGE_GLASS_BORDER_ALPHA_LIGHT
}