import Foundation

/// 上游 home/components/ProgressiveTopChrome.kt 的 Swift 对照：渐进顶部浏览器条（10dp 模糊半径、低模糊预算降级、壁纸保护透明度与混色叠加）。
let BILIPAI_PROGRESSIVE_TOP_BLUR_RADIUS_DP: Float = 10

struct ProgressiveTopChromeSpec: Equatable {
    var blurRadiusDp: Float = BILIPAI_PROGRESSIVE_TOP_BLUR_RADIUS_DP
    var lowBlurBudgetForced: Bool
    var scrimAlpha: Float
    var blendsWallpaperColor: Bool
    var clipsToTopChrome: Bool = true
}

func resolveProgressiveTopChromeSpec(wallpaperVisible: Bool, lowBlurBudgetForced: Bool, protectionAlpha: Float) -> ProgressiveTopChromeSpec {
    let alpha = min(max(protectionAlpha, 0), 1)
    return ProgressiveTopChromeSpec(blurRadiusDp: lowBlurBudgetForced ? 0 : BILIPAI_PROGRESSIVE_TOP_BLUR_RADIUS_DP, lowBlurBudgetForced: lowBlurBudgetForced, scrimAlpha: wallpaperVisible ? alpha : 0, blendsWallpaperColor: wallpaperVisible)
}

func shouldUseFallbackScrimForTopChrome(lowBlurBudgetForced: Bool) -> Bool { lowBlurBudgetForced }