import Foundation

// MARK: - 评论区
struct CommentReply: Codable, Identifiable {
    var id: Int { rpid?.value ?? 0 }
    let rpid: FlexibleInt?
    let oid: FlexibleInt?
    let mid: FlexibleInt?
    let content: CommentContent?
    let member: CommentMember?
    let like: FlexibleInt?
    let rcount: FlexibleInt?
    let ctime: FlexibleInt?
    let floor: FlexibleInt?
    let replies: [CommentReply]?
}

/// 宽松标量（字符串/数字/布尔皆可解码，用于评论 URL extra 字段）
struct FlexibleScalar: Codable {
    let string: String?
    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let s = try? c.decode(String.self) { string = s }
        else if let i = try? c.decode(Int.self) { string = String(i) }
        else if let b = try? c.decode(Bool.self) { string = b ? "1" : "0" }
        else { string = nil }
    }
    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(string)
    }
}

struct CommentContentURL: Codable {
    let isGoods: FlexibleBool?
    let extra: [String: FlexibleScalar]?
}

struct CommentPicture: Codable {
    let imgSrc: String?
    let imgWidth: FlexibleInt?
    let imgHeight: FlexibleInt?
}

struct CommentContent: Codable {
    let message: String?
    let urls: [String: CommentContentURL]?
    var pictures: [CommentPicture]? = nil
}

struct CommentMember: Codable {
    let uname: String?
    let face: String?
    let level: FlexibleInt?
    let vipType: FlexibleInt?
}

struct CommentPage: Codable {
    let num: FlexibleInt?
    let size: FlexibleInt?
    let count: FlexibleInt?
}

struct CommentPayload: Codable {
    let replies: [CommentReply]?
    let page: CommentPage?
    let topReplies: [CommentReply]?
}

struct EmptyPayload: Codable {}

// MARK: - 直播
struct LiveRoom: Codable, Identifiable {
    var id: Int { roomid?.value ?? 0 }
    let roomid: FlexibleInt?
    let uid: FlexibleInt?
    let uname: String?
    let title: String?
    let userCover: String?
    let cover: String?
    let online: FlexibleInt?
    let areaName: String?
    let parentAreaName: String?
    let liveStatus: FlexibleInt?
}

struct LiveListPayload: Codable {
    let list: [LiveRoom]?
}

struct LiveRoomInfo: Codable {
    let roomId: FlexibleInt?
    let title: String?
    let cover: String?
    let liveStatus: FlexibleInt?
    let online: FlexibleInt?
    let areaName: String?
    let uid: FlexibleInt?
}

struct LiveAnchorInfo: Codable {
    let baseInfo: LiveAnchorBase?
}

struct LiveAnchorBase: Codable {
    let uname: String?
    let face: String?
    let mid: FlexibleInt?
}

struct LiveRoomDetail: Codable {
    let roomInfo: LiveRoomInfo?
    let anchorInfo: LiveAnchorInfo?
}

struct LiveRoomDetailPayload: Codable {
    let data: LiveRoomDetail?
}

struct LiveURLInfo: Codable {
    let host: String?
    let extra: String?
}

struct LiveCodec: Codable {
    let codecName: String?
    let currentQn: FlexibleInt?
    let urlInfo: [LiveURLInfo]?
    let baseUrl: String?
}

struct LiveFormat: Codable {
    let formatName: String?
    let codec: [LiveCodec]?
}

struct LiveStream: Codable {
    let protocolName: String?
    let format: [LiveFormat]?
}

struct LivePlayURLPayload: Codable {
    let playurlInfo: LivePlayURLInfo?
}

struct LivePlayURLInfo: Codable {
    let playurl: LivePlayURLRoot?
}

struct LivePlayURLRoot: Codable {
    let stream: [LiveStream]?
}

// MARK: - 私信（属性使用 camelCase 以匹配 BiliTransport 的 convertFromSnakeCase 解码策略）
struct IMSession: Codable, Identifiable, Hashable {
    var id: Int { talkerId?.value ?? 0 }
    let talkerId: FlexibleInt?
    let sessionType: FlexibleInt?
    let accountInfo: IMAccount?
    let lastMsg: IMLastMsg?
    let unreadCount: FlexibleInt?
    let isTop: FlexibleInt?
}

struct IMAccount: Codable, Hashable {
    let name: String?
    let face: String?
    let mid: FlexibleInt?
}

struct IMLastMsg: Codable, Hashable {
    let content: String?
    let timestamp: FlexibleInt?
}

struct IMSessionPayload: Codable {
    let sessionList: [IMSession]?
}

struct IMMessage: Codable, Identifiable {
    var id: String { msgSeqno.map { String($0.value) } ?? UUID().uuidString }
    let msgSeqno: FlexibleInt?
    let senderUid: FlexibleInt?
    let timestamp: FlexibleInt?
    let content: String?
    let msgType: FlexibleInt?
    let msgKey: FlexibleInt?
}

struct IMMessagePayload: Codable {
    let messages: [IMMessage]?
}

// MARK: - 稍后再看 / 空间 / 搜索扩展 / 字幕
struct WatchLaterPayload: Codable {
    let list: [FeedItem]?
}

struct SpaceCard: Codable {
    let mid: FlexibleInt?
    let name: String?
    let face: String?
    let sign: String?
    let fans: FlexibleInt?
    let attention: FlexibleInt?
    let level: FlexibleInt?
}

struct SpaceCardPayload: Codable {
    let card: SpaceCard?
    let archiveCount: FlexibleInt?
}

struct SpaceVideoList: Codable {
    let vlist: [FeedItem]?
}

struct SpaceVideoPayload: Codable {
    let list: SpaceVideoList?
}

struct SearchUser: Codable, Identifiable {
    var id: Int { mid?.value ?? 0 }
    let mid: FlexibleInt?
    let uname: String?
    let usign: String?
    let face: String?
    let fans: FlexibleInt?
    let videos: FlexibleInt?
}

struct SearchMediaBangumi: Codable, Identifiable {
    var id: Int { seasonId?.value ?? 0 }
    let seasonId: FlexibleInt?
    let title: String?
    let cover: String?
    let rating: MediaRating?
    let pubDate: String?
}

struct MediaRating: Codable {
    let score: FlexibleInt?
}

struct SearchMixedPayload: Codable {
    let result: [SearchMixedItem]?
}

struct SearchMixedItem: Codable {
    let type: String?
    let data: SearchMixedData?
}

struct SearchMixedData: Codable {
    let mid: FlexibleInt?
    let uname: String?
    let usign: String?
    let face: String?
    let fans: FlexibleInt?
    let seasonId: FlexibleInt?
    let title: String?
    let cover: String?
}

struct SubtitleEntry: Codable {
    let from: Double?
    let to: Double?
    let content: String?
}

struct SubtitleDocument: Codable {
    let body: [SubtitleEntry]?
}

struct SubtitleTrack: Codable, Identifiable {
    var id: String { subtitleId ?? lan ?? UUID().uuidString }
    let subtitleId: String?
    let lan: String?
    let lanDoc: String?
    let subtitleUrl: String?
}

struct SubtitleInfo: Codable {
    let subtitles: [SubtitleTrack]?
}

/// 视频章节/看点（适配上游 ViewPoint / view_points）
struct ViewPoint: Codable, Identifiable {
    var id: Int { from?.value ?? 0 }
    let content: String?
    let from: FlexibleInt?
    let to: FlexibleInt?
    let imgUrl: String?
    let logoUrl: String?
    let type: FlexibleInt?
}

struct PlayerV2Data: Codable {
    let subtitle: SubtitleInfo?
    let viewPoints: [ViewPoint]?
    let lastPlayCid: FlexibleInt?
    let lastPlayTime: FlexibleInt?
    let onlineCount: FlexibleInt?
}

struct DownloadRecord: Codable, Identifiable {
    let id: String
    let bvid: String
    let cid: Int
    let aid: Int
    let title: String
    let quality: Int
    let videoPath: String
    let audioPath: String?
    var completed: Bool
    var progress: Double
    let createdAt: Date
    /// queued / downloading / paused / completed / failed（旧记录为 nil，按 completed 推断）
    var status: String? = nil
    var sourceVideoURL: String? = nil
    var sourceAudioURL: String? = nil
    /// 自动重试次数与最早可重试时间（上游 DownloadRetryPolicy 对应字段）
    var automaticRetries: Int? = nil
    var retryNotBefore: Date? = nil
}