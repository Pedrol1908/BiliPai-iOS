import Foundation

/// 上游 dynamic/components/DynamicRichTextPolicy.kt 的 Swift 对照：动态富文本（5 类节点标签、6 个链接前缀 URL:/USER:/USERNAME:/VOTE:/TOPIC:/TOPICKW: 的动作解析、#标签# 正则与 WEB/LINK/URL 话题节点判定）。
let DYNAMIC_RICH_TEXT_URL_TAG = "URL"
let DYNAMIC_RICH_TEXT_USER_TAG = "USER"
let DYNAMIC_RICH_TEXT_VOTE_TAG = "VOTE"
let DYNAMIC_RICH_TEXT_TOPIC_TAG = "TOPIC"
let DYNAMIC_RICH_TEXT_TOPIC_KEYWORD_TAG = "TOPIC_KEYWORD"
let DYNAMIC_RICH_TEXT_LINK_URL_PREFIX = "URL:"
let DYNAMIC_RICH_TEXT_LINK_USER_PREFIX = "USER:"
let DYNAMIC_RICH_TEXT_LINK_USER_NAME_PREFIX = "USERNAME:"
let DYNAMIC_RICH_TEXT_LINK_VOTE_PREFIX = "VOTE:"
let DYNAMIC_RICH_TEXT_LINK_TOPIC_ID_PREFIX = "TOPIC:"
let DYNAMIC_RICH_TEXT_LINK_TOPIC_KEYWORD_PREFIX = "TOPICKW:"
let DYNAMIC_SINGLE_HASH_TAG_PATTERN = "^#([^#\\n\\r\\t]+)#$"

enum DynamicRichTextLinkActionSpec: Equatable {
    case url(String)
    case user(mid: Int64)
    case userName(String)
    case vote(voteId: Int64)
    case topicId(topicId: Int64)
    case topicKeyword(String)
}

func resolveDynamicRichTextLinkActionSpec(_ tag: String) -> DynamicRichTextLinkActionSpec? {
    if tag.hasPrefix(DYNAMIC_RICH_TEXT_LINK_URL_PREFIX) { return .url(String(tag.dropFirst(DYNAMIC_RICH_TEXT_LINK_URL_PREFIX.count))) }
    if tag.hasPrefix(DYNAMIC_RICH_TEXT_LINK_USER_PREFIX) {
        if let mid = Int64(tag.dropFirst(DYNAMIC_RICH_TEXT_LINK_USER_PREFIX.count)), mid > 0 { return .user(mid: mid) }
        return nil
    }
    if tag.hasPrefix(DYNAMIC_RICH_TEXT_LINK_USER_NAME_PREFIX) {
        let name = String(tag.dropFirst(DYNAMIC_RICH_TEXT_LINK_USER_NAME_PREFIX.count)).trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? nil : .userName(name)
    }
    if tag.hasPrefix(DYNAMIC_RICH_TEXT_LINK_VOTE_PREFIX) {
        if let voteId = Int64(tag.dropFirst(DYNAMIC_RICH_TEXT_LINK_VOTE_PREFIX.count)), voteId > 0 { return .vote(voteId: voteId) }
        return nil
    }
    if tag.hasPrefix(DYNAMIC_RICH_TEXT_LINK_TOPIC_ID_PREFIX) {
        if let topicId = Int64(tag.dropFirst(DYNAMIC_RICH_TEXT_LINK_TOPIC_ID_PREFIX.count)), topicId > 0 { return .topicId(topicId: topicId) }
        return nil
    }
    if tag.hasPrefix(DYNAMIC_RICH_TEXT_LINK_TOPIC_KEYWORD_PREFIX) {
        let keyword = String(tag.dropFirst(DYNAMIC_RICH_TEXT_LINK_TOPIC_KEYWORD_PREFIX.count)).trimmingCharacters(in: .whitespacesAndNewlines)
        return keyword.isEmpty ? nil : .topicKeyword(keyword)
    }
    return nil
}

func isDynamicRichTextTopicLikeNodeSpec(nodeType: String, token: String, jumpUrl: String?) -> Bool {
    var normalized = nodeType.trimmingCharacters(in: .whitespacesAndNewlines)
    if normalized.hasPrefix("RICH_TEXT_NODE_TYPE_") { normalized = String(normalized.dropFirst("RICH_TEXT_NODE_TYPE_".count)) }
    normalized = normalized.uppercased()
    if normalized == "TOPIC" || normalized == "TAG" { return true }
    if ["WEB", "LINK", "URL"].contains(normalized) {
        let trimmed = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.range(of: DYNAMIC_SINGLE_HASH_TAG_PATTERN, options: .regularExpression) != nil else { return false }
        let url = (jumpUrl ?? "").lowercased()
        return url.isEmpty || url.contains("search.bilibili.com") || url.hasPrefix("bilibili://search") || url.contains("topic")
    }
    return false
}