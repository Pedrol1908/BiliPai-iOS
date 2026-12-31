import Foundation

/// 上游 OfficialWallpaperSelectionPolicy.kt 的 Swift 对照：官方壁纸缩略图/详情图 URL 选择。
enum OfficialWallpaperSelectionPolicy {
    static func resolveThumbnailURL(_ item: SplashWallpaperItem) -> String {
        SplashWallpaperRandomPoolPolicy.normalizeSplashWallpaperURL(item.thumb.isEmpty ? item.image : item.thumb)
    }

    static func resolveDetailURL(_ item: SplashWallpaperItem) -> String {
        SplashWallpaperRandomPoolPolicy.normalizeSplashWallpaperURL(item.image.isEmpty ? item.thumb : item.image)
    }
}
