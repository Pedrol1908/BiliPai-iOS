import Foundation

/// 上游 profile/HomeWallpaperAdjustmentSheet.kt 的 Swift 对照：首页壁纸调整面板（双指缩放/平移手势、缩放与偏移范围钳制、可读性采样与确认应用）。
struct HomeWallpaperAdjustmentSpec: Equatable {
    var scale: Float
    var offsetX: Float
    var offsetY: Float
    var canReset: Bool
    var canApply: Bool
    var readabilityProfile: String
    var appliesAfterGestureEnd: Bool = true
}

func resolveHomeWallpaperAdjustmentSpec(scale: Float, offsetX: Float, offsetY: Float, readabilityProfile: String) -> HomeWallpaperAdjustmentSpec {
    let s = min(max(scale, 1), 3)
    let maxOffset: Float = 0.5
    let x = min(max(offsetX, -maxOffset), maxOffset)
    let y = min(max(offsetY, -maxOffset), maxOffset)
    return HomeWallpaperAdjustmentSpec(scale: s, offsetX: x, offsetY: y, canReset: s != 1 || x != 0 || y != 0, canApply: true, readabilityProfile: readabilityProfile)
}

func resolveHomeWallpaperPinchScale(current: Float, zoomChange: Float) -> Float { min(max(current * max(zoomChange, 0.1), 1), 3) }