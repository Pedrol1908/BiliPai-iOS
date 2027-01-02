import Foundation

/// 上游 settings/ui/SettingsOpaqueSurfaceHost.kt 的 Swift 对照：设置页不透明视觉衬底（动态壁纸根持有不叠加；静态壁纸回放根录制，避免 push/pop 半透明叠加）。
struct SettingsOpaqueSurfaceHostConfig: Equatable {
    var sharedWallpaperVisible: Bool
    var movingWallpaperVisible: Bool
    var appliesOpaqueBackdrop: Bool
    var providedWallpaperVisible: Bool
}

func resolveSettingsOpaqueSurfaceHostConfig(backdropVisible: Bool, hasBackdropSource: Bool, rootOwnsMovingWallpaper: Bool) -> SettingsOpaqueSurfaceHostConfig {
    let sharedWallpaper = backdropVisible && hasBackdropSource
    let movingWallpaper = backdropVisible && rootOwnsMovingWallpaper
    return SettingsOpaqueSurfaceHostConfig(sharedWallpaperVisible: sharedWallpaper, movingWallpaperVisible: movingWallpaper, appliesOpaqueBackdrop: !movingWallpaper, providedWallpaperVisible: sharedWallpaper || movingWallpaper)
}

func shouldAccumulateTranslucentSettingsPageFills() -> Bool { false }