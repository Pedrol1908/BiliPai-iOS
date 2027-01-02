import Foundation

/// 上游 message/MessageCenterPolicy.kt 的 Swift 对照：消息中心（4 顶部入口、7 会话分类与 API sessionType 4/9/2/8/3/5/7、私信 4 项未读和、总未读=私信+聚合 4 项、各分类未读映射与 4 入口默认计数）。
enum MessageCenterDestinationSpec: String, Equatable {
    case replyMe = "ReplyMe"
    case atMe = "AtMe"
    case likeMe = "LikeMe"
    case systemNotice = "SystemNotice"
}

struct MessageSessionCategoryDefSpec: Equatable {
    let titleRes: String
    let defaultTitle: String
    let apiSessionType: Int
}

let MESSAGE_SESSION_CATEGORIES_SPEC: [(name: String, def: MessageSessionCategoryDefSpec)] = [
    ("All", MessageSessionCategoryDefSpec(titleRes: "w14_all", defaultTitle: "全部", apiSessionType: 4)),
    ("Follow", MessageSessionCategoryDefSpec(titleRes: "w14_msg_tab_follow", defaultTitle: "关注", apiSessionType: 9)),
    ("Unfollow", MessageSessionCategoryDefSpec(titleRes: "w14_msg_tab_unfollow", defaultTitle: "未关注", apiSessionType: 2)),
    ("Stranger", MessageSessionCategoryDefSpec(titleRes: "w14_msg_tab_stranger", defaultTitle: "陌生人", apiSessionType: 8)),
    ("Group", MessageSessionCategoryDefSpec(titleRes: "w14_msg_tab_group", defaultTitle: "粉丝团", apiSessionType: 3)),
    ("Dustbin", MessageSessionCategoryDefSpec(titleRes: "w14_msg_tab_dustbin", defaultTitle: "拦截", apiSessionType: 5)),
    ("System", MessageSessionCategoryDefSpec(titleRes: "w14_msg_tab_system", defaultTitle: "系统", apiSessionType: 7)),
]

struct MessageUnreadDataSpec: Equatable {
    var followUnread: Int = 0
    var unfollowUnread: Int = 0
    var dustbinUnread: Int = 0
    var customUnread: Int = 0
}

struct MessageFeedUnreadDataSpec: Equatable {
    var reply: Int = 0
    var at: Int = 0
    var like: Int = 0
    var sysMsg: Int = 0
}

struct MessageCenterTopItemSpec: Equatable {
    let title: String
    let unreadCount: Int
    let destination: MessageCenterDestinationSpec
}

struct MessageSessionCategoryItemSpec: Equatable {
    let categoryName: String
    let unreadCount: Int
}

func totalPrivateUnreadCountSpec(_ data: MessageUnreadDataSpec?) -> Int {
    guard let data = data else { return 0 }
    return data.followUnread + data.unfollowUnread + data.dustbinUnread + data.customUnread
}

func totalMessageUnreadCountSpec(_ data: MessageUnreadDataSpec?, _ feed: MessageFeedUnreadDataSpec?) -> Int {
    let feedCount = feed.map { $0.reply + $0.at + $0.like + $0.sysMsg } ?? 0
    return totalPrivateUnreadCountSpec(data) + feedCount
}

func buildMessageCenterTopItemsSpec(_ feed: MessageFeedUnreadDataSpec?) -> [MessageCenterTopItemSpec] {
    [
        MessageCenterTopItemSpec(title: "回复我的", unreadCount: feed?.reply ?? 0, destination: .replyMe),
        MessageCenterTopItemSpec(title: "@我", unreadCount: feed?.at ?? 0, destination: .atMe),
        MessageCenterTopItemSpec(title: "收到的赞", unreadCount: feed?.like ?? 0, destination: .likeMe),
        MessageCenterTopItemSpec(title: "系统通知", unreadCount: feed?.sysMsg ?? 0, destination: .systemNotice),
    ]
}

func unreadCountForCategorySpec(_ categoryName: String, _ data: MessageUnreadDataSpec?) -> Int {
    guard let data = data else { return 0 }
    switch categoryName {
    case "All": return totalPrivateUnreadCountSpec(data)
    case "Follow": return data.followUnread
    case "Unfollow", "Stranger": return data.unfollowUnread
    case "Group": return 0
    case "Dustbin": return data.dustbinUnread
    case "System": return data.customUnread
    default: return 0
    }
}

func buildMessageSessionCategoryItemsSpec(_ data: MessageUnreadDataSpec?) -> [MessageSessionCategoryItemSpec] {
    MESSAGE_SESSION_CATEGORIES_SPEC.map { entry in
        MessageSessionCategoryItemSpec(categoryName: entry.name, unreadCount: unreadCountForCategorySpec(entry.name, data))
    }
}