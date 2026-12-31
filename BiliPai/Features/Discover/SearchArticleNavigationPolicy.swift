import Foundation

/// 上游 SearchArticleNavigationPolicy.kt 的 Swift 对照：专栏/图文目标解析与网页 URL 构建。
enum ArticleNavigationTarget: Equatable {
    case nativeArticle(Int64)
    case nativeDynamic(String)
}

enum SearchArticleNavigationPolicy {
    static let opusIdMinValue: Int64 = 1_000_000_000_000_000

    private static let opusRegex = try! NSRegularExpression(pattern: "(?:^|/)opus/([0-9]+)(?:[/?#]|$)")

    static func buildArticleWebURL(articleId: Int64) -> String? {
        guard articleId > 0 else { return nil }
        return "https://www.bilibili.com/read/cv\(articleId)"
    }

    static func resolveArticleWebURLFromRedirect(articleId: Int64, redirectURL: String?) -> String? {
        guard let fallback = buildArticleWebURL(articleId: articleId) else { return nil }
        guard let redirectURL else { return fallback }
        let trimmed = redirectURL.trimmingCharacters(in: .whitespacesAndNewlines)
        let ns = trimmed as NSString
        let range = NSRange(location: 0, length: ns.length)
        if let match = opusRegex.firstMatch(in: trimmed, range: range), match.numberOfRanges > 1 {
            let opusId = ns.substring(with: match.range(at: 1))
            if !opusId.isEmpty { return "https://www.bilibili.com/opus/\(opusId)" }
        }
        return fallback
    }

    static func resolveArticleNavigationTargetFromRedirect(articleId: Int64, redirectURL: String?) -> ArticleNavigationTarget? {
        guard buildArticleWebURL(articleId: articleId) != nil else { return nil }
        return .nativeArticle(articleId)
    }

    static func resolveArticleNavigationTarget(articleId: Int64) -> ArticleNavigationTarget? {
        guard articleId > 0 else { return nil }
        if articleId >= opusIdMinValue { return .nativeDynamic(String(articleId)) }
        return .nativeArticle(articleId)
    }

    static func resolveArticleWebURL(articleId: Int64) async -> String? {
        guard let fallback = buildArticleWebURL(articleId: articleId), let url = URL(string: fallback) else { return nil }
        var request = URLRequest(url: url)
        request.httpMethod = "HEAD"
        request.timeoutInterval = 15
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            let location = (response as? HTTPURLResponse)?.value(forHTTPHeaderField: "Location")
            return resolveArticleWebURLFromRedirect(articleId: articleId, redirectURL: location)
        } catch {
            return fallback
        }
    }
}
