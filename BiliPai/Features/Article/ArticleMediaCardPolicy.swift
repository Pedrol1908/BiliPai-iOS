import Foundation

/// 上游 ArticleMediaCardPolicy.kt 的 Swift 对照：专栏正文 ops/HTML 媒体卡解析与链接/标题/预览归一化。
struct ArticleLinkCard: Equatable {
    var type: String = ""
    var oid: String = ""
    var title: String = ""
    var cover: String = ""
    var jumpUrl: String = ""
}

struct ArticleMediaPreview: Equatable {
    var url: String = ""
    var width: Int = 0
    var height: Int = 0
}

struct ArticleMediaCardData: Equatable {
    let card: ArticleLinkCard
    let preview: ArticleMediaPreview?
}

enum ArticleMediaCardPolicy {
    private static func stringValue(_ value: Any?) -> String {
        if let string = value as? String { return string }
        if let number = value as? NSNumber { return number.stringValue }
        return ""
    }

    private static func intValue(_ value: Any?) -> Int {
        if let number = value as? NSNumber { return number.intValue }
        if let string = value as? String, let double = Double(string) { return Int(double) }
        return 0
    }

    static func parseArticleOpsMediaCard(insert: [String: Any]) -> ArticleMediaCardData? {
        let kinds = ["article-card", "video-card", "live-card", "vote-card", "goods-card", "mall-card"]
        for kind in kinds {
            guard let card = insert[kind] as? [String: Any] else { continue }
            var title = stringValue(card["title"])
            if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { title = stringValue(card["alt"]) }
            if let result = articleMediaCard(kind: kind, id: stringValue(card["id"]), cover: stringValue(card["url"]), title: title, targetUrl: stringValue(card["jump_url"]), width: intValue(card["width"]), height: intValue(card["height"])) {
                return result
            }
        }
        return nil
    }

    static func parseArticleHtmlMediaCard(imageTag: String) -> ArticleMediaCardData? {
        func attribute(_ name: String) -> String {
            let pattern = "(?is)\\b" + NSRegularExpression.escapedPattern(for: name) + "\\s*=\\s*[\"']([^\"']*)[\"']"
            guard let regex = try? NSRegularExpression(pattern: pattern) else { return "" }
            let range = NSRange(location: 0, length: (imageTag as NSString).length)
            guard let match = regex.firstMatch(in: imageTag, range: range), match.numberOfRanges > 1, let r = Range(match.range(at: 1), in: imageTag) else { return "" }
            return String(imageTag[r])
        }
        let classes = attribute("class").split(whereSeparator: { $0.isWhitespace }).map(String.init)
        guard let kind = classes.first(where: { $0.hasSuffix("-card") }) else { return nil }
        var id = attribute("aid")
        if id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { id = attribute("data-id") }
        if id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { id = attribute("data-aid") }
        if id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { id = attribute("data-article-id") }
        if id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { id = attribute("bvid") }
        var cover = attribute("data-src")
        if cover.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { cover = attribute("src") }
        let width = Int(Double(attribute("width")) ?? 0)
        let height = Int(Double(attribute("height")) ?? 0)
        return articleMediaCard(kind: kind, id: id, cover: cover, title: attribute("alt"), targetUrl: attribute("data-url"), width: width, height: height)
    }

    private static func normalizeArticleLink(_ raw: String) -> String? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return nil }
        if trimmed.hasPrefix("//") { return "https:" + trimmed }
        if trimmed.lowercased().hasPrefix("http://") || trimmed.lowercased().hasPrefix("https://") { return trimmed }
        if trimmed.lowercased().hasPrefix("www.") { return "https://" + trimmed }
        return trimmed
    }

    private static func stripPrefix(_ value: String, _ prefix: String) -> String {
        value.hasPrefix(prefix) ? String(value.dropFirst(prefix.count)) : value
    }

    private static func articleMediaCard(kind: String, id: String, cover: String, title: String, targetUrl: String, width: Int = 0, height: Int = 0) -> ArticleMediaCardData? {
        let cleanedId = id.trimmingCharacters(in: .whitespacesAndNewlines)
        var numericId = cleanedId
        switch kind {
        case "article-card": numericId = stripPrefix(stripPrefix(numericId, "cv"), "CV")
        case "video-card": numericId = stripPrefix(stripPrefix(numericId, "av"), "AV")
        default: break
        }
        let positiveId: Int64? = (!numericId.isEmpty && numericId.allSatisfy { $0.isNumber }) ? Int64(numericId).flatMap { $0 > 0 ? $0 : nil } : nil
        let type: String
        switch kind {
        case "article-card": type = "LINK_CARD_TYPE_OPUS"
        case "video-card": type = "LINK_CARD_TYPE_UGC"
        case "live-card": type = "LINK_CARD_TYPE_LIVE"
        case "vote-card": type = "LINK_CARD_TYPE_VOTE"
        case "goods-card", "mall-card": type = "LINK_CARD_TYPE_GOODS"
        default: return nil
        }
        var target = normalizeArticleLink(targetUrl)
        if target == nil {
            switch kind {
            case "article-card": target = positiveId.map { "https://www.bilibili.com/read/cv" + String($0) }
            case "video-card":
                if cleanedId.range(of: "^BV[a-zA-Z0-9]{10}$", options: .regularExpression) != nil { target = "https://www.bilibili.com/video/" + cleanedId }
                else if let idValue = positiveId { target = "https://www.bilibili.com/video/av" + String(idValue) }
            case "live-card": target = positiveId.map { "https://live.bilibili.com/" + String($0) }
            default: break
            }
        }
        if target == nil && !(kind == "vote-card" && positiveId != nil) { return nil }
        let normalizedCover = normalizeArticleLink(cover) ?? ""
        let resolvedTitle: String
        if !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && title != "undefined" { resolvedTitle = title }
        else {
            switch kind {
            case "article-card": resolvedTitle = "专栏 " + cleanedId
            case "video-card": resolvedTitle = "视频 " + cleanedId
            case "live-card": resolvedTitle = "直播 " + cleanedId
            case "vote-card": resolvedTitle = "投票"
            default: resolvedTitle = "商品"
            }
        }
        let card = ArticleLinkCard(type: type, oid: positiveId.map(String.init) ?? cleanedId, title: resolvedTitle, cover: normalizedCover, jumpUrl: target ?? "")
        let preview = normalizedCover.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : ArticleMediaPreview(url: normalizedCover, width: max(width, 0), height: max(height, 0))
        return ArticleMediaCardData(card: card, preview: preview)
    }
}