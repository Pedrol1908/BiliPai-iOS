import Foundation

/// 上游 profile/OfficialWallpaperSheet.kt 的 Swift 对照：官方壁纸面板（// 协议相对补 https:、http:// 升级 https://，不附加缩放后缀）。
func fixOfficialWallpaperUrl(_ url: String?) -> String {
    guard let url = url, !url.isEmpty else { return "" }
    var newUrl = url
    if newUrl.hasPrefix("//") { newUrl = "https:" + newUrl }
    if newUrl.hasPrefix("http://") { newUrl = newUrl.replacingOccurrences(of: "http://", with: "https://") }
    return newUrl
}

struct OfficialWallpaperSheetSpec: Equatable {
    var urls: [String]
    var allHttps: Bool
    var isEmpty: Bool
}

func resolveOfficialWallpaperSheetSpec(rawUrls: [String?]) -> OfficialWallpaperSheetSpec {
    let urls = rawUrls.map { fixOfficialWallpaperUrl($0) }.filter { !$0.isEmpty }
    return OfficialWallpaperSheetSpec(urls: urls, allHttps: urls.allSatisfy { $0.hasPrefix("https://") }, isEmpty: urls.isEmpty)
}