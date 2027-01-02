import Foundation

/// 上游 SystemNoticeContentPolicy.kt 的 Swift 对照：系统通知内容 `#{label}{link}` 标记与纯文本链接分段解析。
struct SystemNoticeContentSegment: Equatable {
    let text: String
    let link: String?

    init(text: String, link: String? = nil) {
        self.text = text
        self.link = link
    }
}

enum SystemNoticeContentPolicy {
    private static let plainLinkRegex = try! NSRegularExpression(pattern: "(https?://[^\\s]+|www\\.[^\\s]+|BV[a-zA-Z0-9]{10}|av\\d+)", options: [.caseInsensitive])

    static func parseSystemNoticeContentSegments(_ content: String) -> [SystemNoticeContentSegment] {
        if content.isEmpty { return [] }
        var segments: [SystemNoticeContentSegment] = []
        var lastIndex = content.startIndex
        var searchIndex = content.startIndex
        while searchIndex < content.endIndex {
            guard let markerRange = content.range(of: "#{", range: searchIndex..<content.endIndex) else { break }
            let markerStart = markerRange.lowerBound
            guard let labelEndRange = content.range(of: "}{", range: markerRange.upperBound..<content.endIndex) else { break }
            let labelEnd = labelEndRange.lowerBound
            guard let linkEndRange = content.range(of: "}", range: labelEndRange.upperBound..<content.endIndex) else { break }
            let linkEnd = linkEndRange.lowerBound
            if markerStart > lastIndex { appendSystemNoticePlainSegments(target: &segments, text: String(content[lastIndex..<markerStart])) }
            let label = String(content[markerRange.upperBound..<labelEnd]).trimmingCharacters(in: .whitespacesAndNewlines)
            let link = normalizeSystemNoticeLink(String(content[labelEndRange.upperBound..<linkEnd]))
            if !label.isEmpty { segments.append(SystemNoticeContentSegment(text: label, link: link.isEmpty ? nil : link)) }
            lastIndex = linkEndRange.upperBound
            searchIndex = lastIndex
        }
        if lastIndex < content.endIndex { appendSystemNoticePlainSegments(target: &segments, text: String(content[lastIndex..<content.endIndex])) }
        return segments
    }

    private static func appendSystemNoticePlainSegments(target: inout [SystemNoticeContentSegment], text: String) {
        let nsText = text as NSString
        let matches = plainLinkRegex.matches(in: text, range: NSRange(location: 0, length: nsText.length))
        var lastIndex = text.startIndex
        for match in matches {
            guard let range = Range(match.range, in: text) else { continue }
            if range.lowerBound > lastIndex { target.append(SystemNoticeContentSegment(text: String(text[lastIndex..<range.lowerBound]))) }
            let rawLink = String(text[range])
            target.append(SystemNoticeContentSegment(text: rawLink, link: normalizeSystemNoticeLink(rawLink)))
            lastIndex = range.upperBound
        }
        if lastIndex < text.endIndex { target.append(SystemNoticeContentSegment(text: String(text[lastIndex..<text.endIndex]))) }
    }

    private static func normalizeSystemNoticeLink(_ rawLink: String) -> String {
        var unquoted = rawLink.trimmingCharacters(in: .whitespacesAndNewlines)
        if unquoted.count >= 2 && unquoted.hasPrefix("\"") && unquoted.hasSuffix("\"") {
            unquoted = String(unquoted.dropFirst().dropLast())
        }
        unquoted = unquoted.replacingOccurrences(of: "\\/", with: "/").replacingOccurrences(of: "\\u0026", with: "&")
        let lower = unquoted.lowercased()
        if lower.hasPrefix("www.") { return "https://" + unquoted }
        if lower.hasPrefix("bv") || lower.hasPrefix("av") { return "https://www.bilibili.com/video/" + unquoted }
        return unquoted
    }
}