import Foundation

/// 上游 PortraitSharePolicy.kt 的 Swift 对照：竖屏分享文案。
enum PortraitSharePolicy {
    static func buildPortraitShareText(title: String, bvid: String) -> String {
        let url = "https://www.bilibili.com/video/\(bvid)"
        let normalizedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalizedTitle.isEmpty { return url }
        return "【\(normalizedTitle)】\n\(url)"
    }
}