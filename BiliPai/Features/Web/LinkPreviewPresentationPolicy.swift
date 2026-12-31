import Foundation

/// 上游 LinkPreviewPresentationPolicy.kt 的 Swift 对照：链接预览范围/自动加载模式、纯文本 URL 提取、可见数量与紧凑布局判定。
enum LinkPreviewDensity: Equatable { case compact, standard }
enum LinkPreviewScope: Equatable { case allPublic, bilibiliOnly }
enum LinkPreviewLoadMode: Equatable { case auto, wifiOnly, manual }

struct LinkPreviewConfig: Equatable {
    var enabled: Bool = false
    var scope: LinkPreviewScope = .allPublic
    var loadMode: LinkPreviewLoadMode = .auto
}

struct PublicLinkPreview: Equatable {
    var title: String = ""
    var imageUrl: String? = nil
    var isAvatarImage: Bool = false
}

let DEFAULT_VISIBLE_LINK_PREVIEW_LIMIT = 2
let EXPANDED_VISIBLE_LINK_PREVIEW_LIMIT = 6

enum LinkPreviewPresentationPolicy {
    private static let plainTextWebUrlRegex = try! NSRegularExpression(pattern: "https?://[^\\s<>\"'()（）【】《》，。！？；：]+")
    private static let trailingUrlPunctuation: Set<Character> = [".", ",", ";", ":", "!", "?", ")", "]", "}", "。", "，", "；", "：", "！", "？", "）", "】", "》"]

    static func isPreviewTargetAllowedByScope(scope: LinkPreviewScope, isBilibiliTarget: Bool) -> Bool {
        switch scope {
        case .allPublic: return true
        case .bilibiliOnly: return isBilibiliTarget
        }
    }

    static func shouldAutoLoadLinkPreview(loadMode: LinkPreviewLoadMode, isOnWifi: Bool, forceManualLoad: Bool) -> Bool {
        if forceManualLoad { return false }
        switch loadMode {
        case .auto: return true
        case .wifiOnly: return isOnWifi
        case .manual: return false
        }
    }

    static func extractPlainTextWebUrls(text: String) -> [(NSRange, String)] {
        if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || text.range(of: "http", options: .caseInsensitive) == nil { return [] }
        let ns = text as NSString
        let matches = plainTextWebUrlRegex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        var results: [(NSRange, String)] = []
        for match in matches {
            var endExclusive = match.range.location + match.range.length
            while endExclusive > match.range.location {
                let ch = ns.substring(with: NSRange(location: endExclusive - 1, length: 1)).first ?? " "
                if trailingUrlPunctuation.contains(ch) { endExclusive -= 1 } else { break }
            }
            if endExclusive <= match.range.location { continue }
            let range = NSRange(location: match.range.location, length: endExclusive - match.range.location)
            results.append((range, ns.substring(with: range)))
        }
        return results
    }

    static func resolveVisibleLinkPreviewCount(totalCount: Int, expanded: Bool) -> Int {
        if totalCount <= 0 { return 0 }
        let cap = expanded ? EXPANDED_VISIBLE_LINK_PREVIEW_LIMIT : DEFAULT_VISIBLE_LINK_PREVIEW_LIMIT
        return min(totalCount, cap)
    }

    static func resolveHiddenLinkPreviewCount(totalCount: Int, expanded: Bool) -> Int {
        if expanded { return 0 }
        return max(min(totalCount, EXPANDED_VISIBLE_LINK_PREVIEW_LIMIT) - DEFAULT_VISIBLE_LINK_PREVIEW_LIMIT, 0)
    }

    static func shouldUseCompactPreviewLayout(density: LinkPreviewDensity, preview: PublicLinkPreview) -> Bool {
        density == .compact || preview.isAvatarImage || preview.imageUrl == nil
    }
}