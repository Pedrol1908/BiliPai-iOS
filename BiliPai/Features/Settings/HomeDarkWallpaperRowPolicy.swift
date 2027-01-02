import Foundation

/// 上游 settings/HomeDarkWallpaperRow.kt 的 Swift 对照：首页深色壁纸设置行（当前壁纸预览、变换方式、选择图片入口与恢复默认）。
struct HomeDarkWallpaperRowSpec: Equatable {
    var hasCustomWallpaper: Bool
    var previewUrl: String?
    var transformMode: String
    var canPickImage: Bool
    var canRestoreDefault: Bool
}

func resolveHomeDarkWallpaperRowSpec(wallpaperUrl: String?, transformMode: String, pickerAvailable: Bool) -> HomeDarkWallpaperRowSpec {
    let url = wallpaperUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return HomeDarkWallpaperRowSpec(hasCustomWallpaper: !url.isEmpty, previewUrl: url.isEmpty ? nil : url, transformMode: transformMode, canPickImage: pickerAvailable, canRestoreDefault: !url.isEmpty)
}

func resolveHomeDarkWallpaperTransformMode(_ raw: String?) -> String {
    switch (raw ?? "").lowercased() {
    case "cover": return "COVER"
    case "contain": return "CONTAIN"
    case "tile": return "TILE"
    default: return "COVER"
    }
}