import Foundation

extension BiliAPI {
    /// 消息中心未读数（上游 getFeedUnread / x/msgfeed/unread）
    func messageFeedUnread() async throws -> MessageFeedUnread {
        try await transport.request("/x/msgfeed/unread", params: [
            ("build", "0"), ("mobi_app", "web"), ("web_location", "333.1365")
        ])
    }

    /// 回复我的（上游 getReplyFeed / x/msgfeed/reply）
    func replyFeed(cursor: MessageFeedCursor? = nil) async throws -> MessageFeedReplyData {
        var params: [(String, String)] = [("platform", "web"), ("mobi_app", "web"), ("build", "0"), ("web_location", "333.40164")]
        if let id = cursor?.id?.value { params.append(("id", "\(id)")) }
        if let time = cursor?.time?.value { params.append(("reply_time", "\(time)")) }
        return try await transport.request("/x/msgfeed/reply", params: params)
    }

    /// @我的（上游 getAtFeed / x/msgfeed/at）
    func atFeed(cursor: MessageFeedCursor? = nil) async throws -> MessageFeedAtData {
        var params: [(String, String)] = [("platform", "web"), ("mobi_app", "web"), ("build", "0"), ("web_location", "333.40164")]
        if let id = cursor?.id?.value { params.append(("id", "\(id)")) }
        if let time = cursor?.time?.value { params.append(("at_time", "\(time)")) }
        return try await transport.request("/x/msgfeed/at", params: params)
    }

    /// 收到的赞（上游 getLikeFeed / x/msgfeed/like，返回 latest 分组）
    func likeFeed(cursor: MessageFeedCursor? = nil) async throws -> MessageFeedLikeBucket {
        var params: [(String, String)] = [("platform", "web"), ("mobi_app", "web"), ("build", "0"), ("web_location", "333.40164")]
        if let id = cursor?.id?.value { params.append(("id", "\(id)")) }
        if let time = cursor?.time?.value { params.append(("like_time", "\(time)")) }
        let data: MessageFeedLikeData = try await transport.request("/x/msgfeed/like", params: params)
        return data.latest ?? MessageFeedLikeBucket(cursor: nil, items: [])
    }

    /// 系统通知（上游 getSystemNotices / message.bilibili.com/x/sys-msg/query_notify_list）
    func systemNotices(cursor: Int? = nil, pageSize: Int = 20) async throws -> [SystemNoticeItem] {
        var params: [(String, String)] = [("page_size", "\(pageSize)"), ("mobi_app", "web"), ("build", "0")]
        if let cursor, cursor > 0 { params.append(("cursor", "\(cursor)")) }
        return try await transport.requestAbsolute("https://message.bilibili.com/x/sys-msg/query_notify_list", params: params)
    }

    /// 删除消息中心条目（上游 deleteFeedItem / x/msgfeed/del，tp: 0 回复/@，1 赞）
    func deleteMessageFeedItem(type: Int, id: Int) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        return try await transport.postForm("https://api.bilibili.com/x/msgfeed/del", params: [
            ("tp", "\(type)"), ("id", "\(id)"), ("build", "0"), ("mobi_app", "web"),
            ("csrf", csrf), ("csrf_token", csrf)
        ])
    }

    /// 设置消息中心条目提醒状态（上游 setFeedNotice / x/msgfeed/notice）
    func setMessageFeedNotice(id: Int, noticeState: Int) async throws -> EmptyPayload {
        let csrf = vault.cookies["bili_jct"] ?? ""
        return try await transport.postForm("https://api.bilibili.com/x/msgfeed/notice", params: [
            ("id", "\(id)"), ("notice_state", "\(noticeState)"), ("tp", "0"), ("platform", "web"),
            ("build", "0"), ("mobi_app", "web"), ("csrf", csrf), ("csrf_token", csrf)
        ])
    }
}
