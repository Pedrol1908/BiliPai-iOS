import Foundation

/// 上游 home/HomeWallpaperBackdrop.kt 的 Swift 对照：首页壁纸背板（壁纸 URI/选择、变换方式、加载状态、全局背板可见与可读性配置）。
struct HomeWallpaperBackdropSpec: Equatable {
    var hasWallpaper: Bool
    var globalBackdropVisible: Bool
    var loadState: String
    var transformScale: Float
    var transformOffsetX: Float
    var transformOffsetY: Float
    var crossfadeOnLoad: Bool = true
    var showsBackdrop: Bool
}

func resolveHomeWallpaperBackdropSpec(wallpaperUri: String?, globalBackdropVisible: Bool, loadState: String, scale: Float, offsetX: Float, offsetY: Float) -> HomeWallpaperBackdropSpec {
    let url = wallpaperUri?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let has = !url.isEmpty
    return HomeWallpaperBackdropSpec(hasWallpaper: has, globalBackdropVisible: globalBackdropVisible, loadState: loadState, transformScale: min(max(scale, 1), 3), transformOffsetX: min(max(offsetX, -0.5), 0.5), transformOffsetY: min(max(offsetY, -0.5), 0.5), showsBackdrop: has && globalBackdropVisible)
}

func shouldShowHomeWallpaperPlaceholder(hasWallpaper: Bool, loadSucceeded: Bool) -> Bool { hasWallpaper && !loadSucceeded }