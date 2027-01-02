import Foundation

/// 上游 dynamic/components/DynamicSidebar.kt 的 Swift 对照：动态侧栏（收起时长 80dp 基准 + 每 100dp 增 40ms 上限 480ms × sqrt(剩余行程)、壁纸保护 0.74/0.80 透明度与头像点击轻触感）。
let DYNAMIC_SIDEBAR_LIVE_FOLD_MAX_MS = 480
let DYNAMIC_SIDEBAR_CONTAINER_LIGHT_ALPHA: Float = 0.74
let DYNAMIC_SIDEBAR_CONTAINER_DARK_ALPHA: Float = 0.80
let DYNAMIC_SIDEBAR_UPDATE_DOT_HEX: UInt32 = 0xFFFF3B30

func sidebarLiveFoldDurationMillisSpec(heightDp: Float, remainingFraction: Float, standardMillis: Int) -> Int {
    let fullDuration = min(Float(standardMillis) + max(heightDp - 80, 0) * 0.4, 480)
    return Int((fullDuration * sqrt(min(max(remainingFraction, 0), 1))).rounded())
}

func resolveDynamicSidebarContainerAlphaSpec(baseAlpha: Float, globalWallpaperVisible: Bool, darkTheme: Bool) -> Float {
    if !globalWallpaperVisible { return baseAlpha }
    return max(baseAlpha, darkTheme ? DYNAMIC_SIDEBAR_CONTAINER_DARK_ALPHA : DYNAMIC_SIDEBAR_CONTAINER_LIGHT_ALPHA)
}

func resolveDynamicSidebarFoldAlphaSpec(progress: Float) -> Float { min(max(progress, 0), 1) }
func shouldClipDynamicSidebarFoldSpec(progress: Float) -> Bool { progress < 1 }