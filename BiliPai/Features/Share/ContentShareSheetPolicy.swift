import Foundation

/// 上游 share/ContentShareSheet.kt 的 Swift 对照：内容分享面板（标题/链接/摘要载荷、复制链接提示、系统分享、外部文本拖拽、锚点形变与关闭）。
struct ContentSharePayloadSpec: Equatable {
    var title: String
    var url: String
    var summary: String?
    var canCopyLink: Bool
    var canSystemShare: Bool
    var supportsExternalTextDrag: Bool
    var usesAnchoredMorph: Bool
}

func resolveContentSharePayloadSpec(title: String, url: String, summary: String?, hasAnchorSource: Bool) -> ContentSharePayloadSpec? {
    let trimmedUrl = url.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmedUrl.isEmpty { return nil }
    let trimmedSummary = summary?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
    return ContentSharePayloadSpec(title: trimmedTitle.isEmpty ? trimmedUrl : trimmedTitle, url: trimmedUrl, summary: trimmedSummary.isEmpty ? nil : trimmedSummary, canCopyLink: true, canSystemShare: true, supportsExternalTextDrag: true, usesAnchoredMorph: hasAnchorSource)
}

func resolveContentShareClipboardText(_ payload: ContentSharePayloadSpec) -> String {
    if let summary = payload.summary { return "\(payload.title)\n\(summary)\n\(payload.url)" }
    return "\(payload.title)\n\(payload.url)"
}

func shouldUseNativeShareSheetWhenNoAnchorSource(hasAnchorSource: Bool) -> Bool { !hasAnchorSource }