import Foundation

/// 上游 plugin/SubscriptionFeedPlugin.kt 的 Swift 对照：订阅源插件（id SUBSCRIPTION_FEED、v1.0.0、能力 FEED_SOURCE/NETWORK/PLUGIN_STORAGE 与 OPML 文件 BOM/UTF-16/UTF-8 解码）。
struct SubscriptionFeedPluginManifestSpec: Equatable {
    var id: String = "SUBSCRIPTION_FEED"
    var name: String = "订阅"
    var descriptionText: String = "关注喜欢的网站，在首页集中阅读更新；支持 RSS、Atom 和 OPML 导入。"
    var version: String = "1.0.0"
    var author: String = "BiliPai"
    var apiVersion: Int = 1
    var capabilities: [String] = ["FEED_SOURCE", "NETWORK", "PLUGIN_STORAGE"]
}

func decodeSubscriptionFileSpec(_ bytes: Data) -> String {
    if bytes.count >= 3 && bytes[0] == 0xEF && bytes[1] == 0xBB && bytes[2] == 0xBF {
        return String(data: bytes.subdata(in: 3..<bytes.count), encoding: .utf8) ?? ""
    }
    if bytes.count >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE {
        return String(data: bytes, encoding: .utf16LittleEndian) ?? ""
    }
    if bytes.count >= 2 && bytes[0] == 0xFE && bytes[1] == 0xFF {
        return String(data: bytes, encoding: .utf16BigEndian) ?? ""
    }
    return (String(data: bytes, encoding: .utf8) ?? "").replacingOccurrences(of: "\u{FEFF}", with: "")
}

func isSubscriptionOpmlContent(_ text: String) -> Bool {
    text.lowercased().contains("<opml") || text.lowercased().contains("<outline")
}

func isSubscriptionSingleLineUrl(_ text: String) -> Bool {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    return !trimmed.isEmpty && !trimmed.contains("\n") && (trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://"))
}