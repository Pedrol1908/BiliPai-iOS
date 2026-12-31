import Foundation
import CoreGraphics

/// 上游 SplashWallpaperPreviewPolicy.kt 的 Swift 对照：开屏壁纸预览宽高比。
enum SplashWallpaperPreviewPolicy {
    static func resolvePreviewAspectRatio(isTabletPreview: Bool, isTabletWindow: Bool, windowWidthPx: Int, windowHeightPx: Int) -> CGFloat {
        if isTabletPreview == isTabletWindow && windowWidthPx > 0 && windowHeightPx > 0 {
            return CGFloat(windowWidthPx) / CGFloat(windowHeightPx)
        }
        return isTabletPreview ? 16.0 / 10.0 : 9.0 / 18.0
    }
}
