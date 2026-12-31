import Foundation

/// 上游 SubscriptionArticleReadingPolicy.kt 的 Swift 对照：订阅文章分享文案。
enum SubscriptionArticleReadingPolicy {
    private static func isHTTPFeedURL(_ raw: String) -> Bool {
        let lower = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return lower.hasPrefix("http://") || lower.hasPrefix("https://")
    }

    static func buildSubscriptionArticleShareText(title: String, sourceTitle: String, link: String) -> String {
        let values = [title, sourceTitle, isHTTPFeedURL(link) ? link : ""]
        return values.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }.joined(separator: "\n")
    }
}