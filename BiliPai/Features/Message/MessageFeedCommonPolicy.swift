import Foundation

/// 上游 message/feed/MessageFeedCommon.kt 的 Swift 对照：消息动态流公共组件（条目头像/标题/时间/摘要、骨架与空态、点击跳转与未读标记）。
struct MessageFeedCommonSpec: Equatable {
    var itemCount: Int
    var isLoading: Bool
    var showsSkeleton: Bool
    var showsEmptyState: Bool
    var hasUnread: Bool
    var canNavigate: Bool = true
}

func resolveMessageFeedCommonSpec(itemCount: Int, isLoading: Bool, unreadCount: Int) -> MessageFeedCommonSpec {
    let count = max(itemCount, 0)
    return MessageFeedCommonSpec(itemCount: count, isLoading: isLoading, showsSkeleton: isLoading && count == 0, showsEmptyState: !isLoading && count == 0, hasUnread: unreadCount > 0)
}

func resolveMessageFeedRelativeTimeLabel(minutesAgo: Int) -> String {
    if minutesAgo < 1 { return "刚刚" }
    if minutesAgo < 60 { return "\(minutesAgo) 分钟前" }
    if minutesAgo < 24 * 60 { return "\(minutesAgo / 60) 小时前" }
    return "\(minutesAgo / (24 * 60)) 天前"
}