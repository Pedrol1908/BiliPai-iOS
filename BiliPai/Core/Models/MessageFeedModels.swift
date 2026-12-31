import Foundation

// MARK: - 消息中心（适配上游 MessageResponse.kt：回复我的/@我/收到的赞/系统通知）
struct MessageFeedCursor: Codable {
    let id: FlexibleInt?
    let time: FlexibleInt?
    let isEnd: FlexibleBool?
}

struct MessageFeedUser: Codable {
    let mid: FlexibleInt?
    let nickname: String?
    let avatar: String?
}

struct MessageFeedUnread: Codable {
    let reply: FlexibleInt?
    let at: FlexibleInt?
    let like: FlexibleInt?
    let sysMsg: FlexibleInt?
}

struct MessageFeedReplyContent: Codable {
    let subjectId: FlexibleInt?
    let rootId: FlexibleInt?
    let sourceId: FlexibleInt?
    let targetId: FlexibleInt?
    let business: String?
    let businessId: FlexibleInt?
    let title: String?
    let image: String?
    let uri: String?
    let nativeUri: String?
    let rootReplyContent: String?
    let sourceContent: String?
    let targetReplyContent: String?
}

struct MessageFeedReplyItem: Codable, Identifiable {
    let itemId: FlexibleInt?
    let user: MessageFeedUser?
    let item: MessageFeedReplyContent?
    let counts: FlexibleInt?
    let isMulti: FlexibleInt?
    let replyTime: FlexibleInt?

    enum CodingKeys: String, CodingKey {
        case itemId = "id"
        case user, item, counts, isMulti, replyTime
    }

    var id: Int { itemId?.value ?? 0 }
}

struct MessageFeedReplyData: Codable {
    let cursor: MessageFeedCursor?
    let items: [MessageFeedReplyItem]?
    let lastViewAt: FlexibleInt?
}

struct MessageFeedAtContent: Codable {
    let type: String?
    let business: String?
    let businessId: FlexibleInt?
    let title: String?
    let image: String?
    let uri: String?
    let nativeUri: String?
    let subjectId: FlexibleInt?
    let rootId: FlexibleInt?
    let targetId: FlexibleInt?
    let sourceId: FlexibleInt?
    let sourceContent: String?
    let hideReplyButton: FlexibleBool?
}

struct MessageFeedAtItem: Codable, Identifiable {
    let itemId: FlexibleInt?
    let user: MessageFeedUser?
    let item: MessageFeedAtContent?
    let atTime: FlexibleInt?

    enum CodingKeys: String, CodingKey {
        case itemId = "id"
        case user, item, atTime
    }

    var id: Int { itemId?.value ?? 0 }
}

struct MessageFeedAtData: Codable {
    let cursor: MessageFeedCursor?
    let items: [MessageFeedAtItem]?
}

struct MessageFeedLikeContent: Codable {
    let subjectId: FlexibleInt?
    let rootId: FlexibleInt?
    let sourceId: FlexibleInt?
    let targetId: FlexibleInt?
    let business: String?
    let businessId: FlexibleInt?
    let title: String?
    let image: String?
    let uri: String?
    let nativeUri: String?
}

struct MessageFeedLikeItem: Codable, Identifiable {
    let itemId: FlexibleInt?
    let users: [MessageFeedUser]?
    let item: MessageFeedLikeContent?
    let counts: FlexibleInt?
    let likeTime: FlexibleInt?
    let noticeState: FlexibleInt?

    enum CodingKeys: String, CodingKey {
        case itemId = "id"
        case users, item, counts, likeTime, noticeState
    }

    var id: Int { itemId?.value ?? 0 }
}

struct MessageFeedLikeBucket: Codable {
    let cursor: MessageFeedCursor?
    let items: [MessageFeedLikeItem]?
}

struct MessageFeedLikeData: Codable {
    let latest: MessageFeedLikeBucket?
    let total: MessageFeedLikeBucket?
}

struct SystemNoticeItem: Codable, Identifiable {
    let noticeId: FlexibleInt?
    let cursor: FlexibleInt?
    let title: String?
    let rawContent: String?
    let timeAt: String?

    enum CodingKeys: String, CodingKey {
        case noticeId = "id"
        case cursor, title
        case rawContent = "content"
        case timeAt
    }

    var id: Int { noticeId?.value ?? (cursor?.value).map { Int($0) } ?? 0 }
    var content: String {
        guard let raw = rawContent else { return "" }
        if let data = raw.data(using: .utf8),
           let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let web = obj["web"] as? String { return web }
        return raw
    }
}
