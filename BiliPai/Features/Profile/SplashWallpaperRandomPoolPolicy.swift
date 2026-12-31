import Foundation

/// 开屏壁纸条目（对应上游 SplashItem 的 thumb/image 字段）。
struct SplashWallpaperItem: Equatable {
    let thumb: String
    let image: String
    init(thumb: String = "", image: String = "") { self.thumb = thumb; self.image = image }
}

enum WallpaperPickerTarget: Equatable {
    case splash, home, homeDark, subscriptionArticle
}

/// 上游 SplashWallpaperRandomPoolPolicy.kt 的 Swift 对照：开屏壁纸 URL 归一化与随机池。
enum SplashWallpaperRandomPoolPolicy {
    static let alpinePageWallpaperURI = "file:///android_asset/wallpapers/alpine_daylight.jpg"

    static func normalizeSplashWallpaperURL(_ url: String?) -> String {
        guard let url else { return "" }
        var normalized = url.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.isEmpty { return "" }
        if normalized.hasPrefix("//") {
            normalized = "https:" + normalized
        } else if normalized.hasPrefix("http://") {
            normalized = "https://" + normalized.dropFirst("http://".count)
        }
        return normalized
    }

    static func isUserSelectedSplashWallpaperURI(_ uri: String?) -> Bool {
        guard let uri else { return false }
        let normalized = uri.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.isEmpty { return false }
        return normalized.hasPrefix("content://")
            || (normalized.hasPrefix("file://") && !normalized.hasPrefix("file:///android_asset/"))
    }

    static func resolveVisibleSplashWallpaperPool(_ items: [SplashWallpaperItem]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for item in items {
            let raw = item.thumb.isEmpty ? item.image : item.thumb
            let normalized = normalizeSplashWallpaperURL(raw)
            if !normalized.isEmpty && seen.insert(normalized).inserted {
                result.append(normalized)
            }
        }
        return result
    }
}
