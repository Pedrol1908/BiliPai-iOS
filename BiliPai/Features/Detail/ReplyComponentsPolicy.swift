import Foundation

/// 上游 video/ui/components/ReplyComponents.kt 的 Swift 对照：回复组件（富评论 5 种链接前缀解析、5 条正则（时间戳/URL/BV/文章 id/投票）、5 个内部徽章 id、4 个语义标签前缀、3 条折叠预览与 512px 装饰解码上限、512 条标题缓存清空阈值）。
let COMMENT_INLINE_UP_BADGE_ID = "comment_inline_up_badge"
let COMMENT_INLINE_VERIFY_PERSONAL_BADGE_ID = "comment_inline_verify_personal_badge"
let COMMENT_INLINE_VERIFY_ORGANIZATION_BADGE_ID = "comment_inline_verify_organization_badge"
let COMMENT_INLINE_TOP_BADGE_ID = "comment_inline_top_badge"
let COMMENT_INLINE_CHARGED_BADGE_ID = "comment_inline_charged_badge"
let COMMENT_URL_TAG = "URL"
let COMMENT_TIMESTAMP_TAG = "TIMESTAMP"
let COMMENT_USER_TAG = "USER"
let COMMENT_TOPIC_TAG = "TOPIC"
let COMMENT_VOTE_TAG = "VOTE"
let RICH_COMMENT_LINK_URL_PREFIX = "URL:"
let RICH_COMMENT_LINK_USER_PREFIX = "USER:"
let RICH_COMMENT_LINK_TOPIC_PREFIX = "TOPIC:"
let RICH_COMMENT_LINK_VOTE_PREFIX = "VOTE:"
let RICH_COMMENT_LINK_TS_PREFIX = "TS:"
let COMMENT_TIMESTAMP_PATTERN = #"(?<!\d)(\d{1,2})\s*[:：]\s*(\d{2})(?:\s*[:：]\s*(\d{2}))?(?!\d)"#
let COMMENT_URL_PATTERN = #"((https?|bilibili|bili|ftp|file)://[-a-zA-Z0-9+&@#/%?=~_|!:,.;]*[-a-zA-Z0-9+&@#/%=~_|])"#
let COMMENT_INLINE_BVID_PATTERN = #"(?<![A-Za-z0-9])BV[a-zA-Z0-9]{10}(?![A-Za-z0-9])"#
let COMMENT_INLINE_ARTICLE_ID_PATTERN = #"(?<![A-Za-z0-9])(cv|rl)(\d+)(?![A-Za-z0-9])"#
let COMMENT_VOTE_PATTERN = #"\{vote:(\d+)\}"#
let COLLAPSED_SUB_REPLY_PREVIEW_LIMIT = 3
let COMMENT_PICTURE_TAG_PREFIX = "comment_picture_"
let COMMENT_ACTION_BUTTON_TAG_PREFIX = "comment_action_button_"
let COMMENT_SUB_REPLY_PREVIEW_TAG_PREFIX = "comment_sub_reply_preview_"
let COMMENT_VIEW_ALL_REPLIES_TAG_PREFIX = "comment_view_all_replies_"
let COMMENT_DECORATION_DECODE_MAX_PX = 512
let REPLY_VIDEO_TITLE_CACHE_MAX_ENTRIES = 512

enum RichCommentLinkActionSpec: Equatable {
    case url(String)
    case user(Int64)
    case topic(String)
    case vote(Int64)
    case timestamp(Int64)
}

func resolveRichCommentLinkActionSpec(tag: String) -> RichCommentLinkActionSpec? {
    if tag.hasPrefix(RICH_COMMENT_LINK_URL_PREFIX) {
        return .url(String(tag.dropFirst(RICH_COMMENT_LINK_URL_PREFIX.count)))
    }
    if tag.hasPrefix(RICH_COMMENT_LINK_USER_PREFIX) {
        if let value = Int64(String(tag.dropFirst(RICH_COMMENT_LINK_USER_PREFIX.count))), value > 0 { return .user(value) }
        return nil
    }
    if tag.hasPrefix(RICH_COMMENT_LINK_TOPIC_PREFIX) {
        let topic = String(tag.dropFirst(RICH_COMMENT_LINK_TOPIC_PREFIX.count))
        return topic.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : .topic(topic)
    }
    if tag.hasPrefix(RICH_COMMENT_LINK_VOTE_PREFIX) {
        if let value = Int64(String(tag.dropFirst(RICH_COMMENT_LINK_VOTE_PREFIX.count))), value > 0 { return .vote(value) }
        return nil
    }
    if tag.hasPrefix(RICH_COMMENT_LINK_TS_PREFIX) {
        if let value = Int64(String(tag.dropFirst(RICH_COMMENT_LINK_TS_PREFIX.count))) { return .timestamp(value) }
        return nil
    }
    return nil
}

func shouldClearReplyVideoTitleCacheSpec(currentCount: Int) -> Bool {
    currentCount >= REPLY_VIDEO_TITLE_CACHE_MAX_ENTRIES
}