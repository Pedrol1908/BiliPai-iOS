import Foundation

/// 上游 video/ui/section/VideoInfoSection.kt 的 Swift 对照：视频简介（URL/BV/话题/@提及 四个正则、descV2 type=2 且 bizId>0 的 UP 主空间链接、初始展开需默认展开且存在简介或标签）。
let VIDEO_DESCRIPTION_URL_TAG = "VIDEO_DESCRIPTION_URL"
let VIDEO_DESCRIPTION_URL_PATTERN = #"((https?|ftp|file)://[-a-zA-Z0-9+&@#/%?=~_|!:,.;]*[-a-zA-Z0-9+&@#/%=~_|])"#
let VIDEO_DESCRIPTION_INLINE_BVID_PATTERN = #"(?<![A-Za-z0-9])BV[a-zA-Z0-9]{10}(?![A-Za-z0-9])"#
let VIDEO_DESCRIPTION_TOPIC_PATTERN = #"#[^#\s，。,.!?！？；;:：、]+#?"#
let VIDEO_DESCRIPTION_MENTION_PATTERN = #"@[^\s@,，。:：;；!！?？/\\]{1,32}"#

func resolveVideoInfoInitialExpandedStateSpec(hasDescription: Bool, hasTags: Bool, defaultExpanded: Bool = false) -> Bool {
    defaultExpanded && (hasDescription || hasTags)
}

func resolveVideoDescriptionSegmentLinkSpec(type: Int, bizId: Int64, rawText: String) -> String? {
    if type == 2 && bizId > 0 && !rawText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        return "https://space.bilibili.com/\(bizId)"
    }
    return nil
}

func collectVideoDescriptionMatchesSpec(_ text: String, pattern: String, caseInsensitive: Bool = false) -> [String] {
    var options: NSRegularExpression.Options = []
    if caseInsensitive { options.insert(.caseInsensitive) }
    guard let regex = try? NSRegularExpression(pattern: pattern, options: options) else { return [] }
    let ns = text as NSString
    let matches = regex.matches(in: text, options: [], range: NSRange(location: 0, length: ns.length))
    return matches.map { ns.substring(with: $0.range) }
}

func containsVideoDescriptionInlineBvidSpec(_ text: String) -> Bool {
    !collectVideoDescriptionMatchesSpec(text, pattern: VIDEO_DESCRIPTION_INLINE_BVID_PATTERN, caseInsensitive: true).isEmpty
}

func collectVideoDescriptionTopicsSpec(_ text: String) -> [String] {
    collectVideoDescriptionMatchesSpec(text, pattern: VIDEO_DESCRIPTION_TOPIC_PATTERN)
}

func collectVideoDescriptionMentionsSpec(_ text: String) -> [String] {
    collectVideoDescriptionMatchesSpec(text, pattern: VIDEO_DESCRIPTION_MENTION_PATTERN)
}