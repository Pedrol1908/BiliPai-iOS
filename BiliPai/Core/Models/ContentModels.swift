import Foundation

/// 服务端个别字段可能返回字符串或数字，这里统一宽松解码
struct FlexibleInt: Codable, Hashable {
    let value: Int
    init(_ v: Int = 0) { value = v }
    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let i = try? c.decode(Int.self) { value = i }
        else if let s = try? c.decode(String.self) { value = Int(s) ?? 0 }
        else { value = 0 }
    }
    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(value)
    }
}

struct Owner: Codable {
    let mid: FlexibleInt?
    let name: String?
    let face: String?
}

struct VideoStat: Codable {
    let view: FlexibleInt?
    let danmaku: FlexibleInt?
    let reply: FlexibleInt?
    let like: FlexibleInt?
    let coin: FlexibleInt?
    let favorite: FlexibleInt?
    let share: FlexibleInt?
}

struct FeedItem: Codable, Identifiable, Equatable {
    static func == (lhs: FeedItem, rhs: FeedItem) -> Bool { lhs.bvid == rhs.bvid && lhs.title == rhs.title }
    var id: String { bvid ?? "aid-\(aid?.value ?? 0)" }
    let bvid: String?
    let aid: FlexibleInt?
    let cid: FlexibleInt?
    let title: String?
    let pic: String?
    let desc: String?
    let duration: FlexibleInt?
    let pubdate: FlexibleInt?
    /// 观看进度（秒），稍后再看用于判断已看完/未看完；旧数据缺失时为 nil
    let progress: FlexibleInt? = nil
    let owner: Owner?
    let stat: VideoStat?
}

struct VideoPage: Codable, Identifiable {
    var id: Int { cid?.value ?? page?.value ?? 0 }
    let cid: FlexibleInt?
    let page: FlexibleInt?
    let part: String?
    let duration: FlexibleInt?
}

struct VideoDetail: Codable {
    let bvid: String?
    let aid: FlexibleInt?
    let cid: FlexibleInt?
    let title: String?
    let pic: String?
    let desc: String?
    let duration: FlexibleInt?
    let pubdate: FlexibleInt?
    let owner: Owner?
    let stat: VideoStat?
    let pages: [VideoPage]?
    let dynamic: String?
    let ugcSeason: UgcSeason?
}

// MARK: - 视频合集（适配上游 UgcSeason / UgcSection / UgcEpisode）
struct UgcEpisodeArc: Codable {
    let aid: FlexibleInt?
    let pic: String?
    let title: String?
    let duration: FlexibleInt?
    let stat: VideoStat?
}

struct UgcEpisode: Codable, Identifiable {
    let episodeId: FlexibleInt?
    let aid: FlexibleInt?
    let bvid: String?
    let cid: FlexibleInt?
    let title: String?
    let arc: UgcEpisodeArc?
    let pages: [VideoPage]?
    let badge: String?

    enum CodingKeys: String, CodingKey {
        case episodeId = "id"
        case aid, bvid, cid, title, arc, pages, badge
    }

    var id: Int { episodeId?.value ?? aid?.value ?? 0 }
    var displayTitle: String {
        if let t = title, !t.isEmpty { return t }
        return "第\(id)集"
    }
    var displayCover: String? { arc?.pic }
    var durationSeconds: Int? { arc?.duration?.value ?? pages?.first?.duration?.value }
}

struct UgcSection: Codable, Identifiable {
    let seasonId: FlexibleInt?
    let sectionId: FlexibleInt?
    let title: String?
    let episodes: [UgcEpisode]?

    enum CodingKeys: String, CodingKey {
        case seasonId
        case sectionId = "id"
        case title, episodes
    }

    var id: Int { sectionId?.value ?? seasonId?.value ?? 0 }
}

struct UgcSeason: Codable, Identifiable {
    let seasonId: FlexibleInt?
    let title: String?
    let cover: String?
    let mid: FlexibleInt?
    let epCount: FlexibleInt?
    let intro: String?
    let desc: String?
    let sections: [UgcSection]?

    enum CodingKeys: String, CodingKey {
        case seasonId = "id"
        case title, cover, mid, intro, desc, sections
        case epCount
    }

    var id: Int { seasonId?.value ?? 0 }
    var displayIntro: String {
        if let i = intro, !i.isEmpty { return i }
        return desc ?? ""
    }
}

struct DASHStream: Codable {
    let id: FlexibleInt?
    let baseUrl: String?
    let backupUrl: [String]?
    let bandwidth: FlexibleInt?
    let codecs: String?
    let width: FlexibleInt?
    let height: FlexibleInt?
    let mimeType: String?
}

struct DASHManifest: Codable {
    let video: [DASHStream]?
    let audio: [DASHStream]?
}

struct DURLItem: Codable {
    let url: String?
    let backupUrl: [String]?
    let size: FlexibleInt?
    let length: FlexibleInt?
}

struct PlaybackSource: Codable {
    let dash: DASHManifest?
    let durl: [DURLItem]?
    let quality: FlexibleInt?
    let format: String?
    let acceptQuality: [FlexibleInt]?
    let acceptDescription: [String]?
}

struct SearchPayload: Codable {
    let result: [FeedItem]?
    let numResults: FlexibleInt?
}

struct BangumiItem: Codable, Identifiable {
    var id: Int { seasonId?.value ?? 0 }
    let seasonId: FlexibleInt?
    let title: String?
    let cover: String?
    let evaluate: String?
    let score: FlexibleInt?
    let pubDate: String?
    let styles: [String]?
    let areas: [String]?
    let total: FlexibleInt?
}

struct BangumiPayload: Codable {
    let list: [BangumiItem]?
}

struct DynamicUser: Codable {
    let uid: FlexibleInt?
    let uname: String?
    let face: String?
}

struct DynamicDesc: Codable {
    let dynamicId: FlexibleInt?
    let timestamp: FlexibleInt?
    let userProfile: DynamicUserProfile?
}

struct DynamicUserProfile: Codable {
    let info: DynamicUser?
}

/// 动态基础信息（上游 DynamicBasic：评论区/互动参数）
struct DynamicBasicInfo: Codable {
    let commentIdStr: String?
    let commentType: FlexibleInt?
    let ridStr: String?
    let isOnlyFans: FlexibleBool?
}

struct DynamicEntry: Codable, Identifiable {
    var id: String { dynamicId.map { String($0.value) } ?? desc?.dynamicId.map { String($0.value) } ?? "card-\(card?.prefix(24) ?? "")" }
    let dynamicId: FlexibleInt?
    let type: String?
    let timestamp: FlexibleInt?
    let card: String?
    let user: DynamicUser?
    let desc: DynamicDesc?
    let basic: DynamicBasicInfo?

    var displayUser: DynamicUser? { user ?? desc?.userProfile?.info }
    var displayTimestamp: FlexibleInt? { timestamp ?? desc?.timestamp }
    /// 动态评论 / 点赞使用的数字 ID
    var numericID: Int? { dynamicId?.value ?? desc?.dynamicId?.value }
}

struct DynamicPayload: Codable {
    let cards: [DynamicEntry]?
}

struct HistoryDetail: Codable {
    let oid: FlexibleInt?
    let bvid: String?
    let cid: FlexibleInt?
    let business: String?
}

struct HistoryEntry: Codable, Identifiable {
    var id: String { bvid ?? history?.bvid ?? history?.oid.map { "oid-\($0.value)" } ?? "history" }
    let bvid: String?
    let cid: FlexibleInt?
    let title: String?
    let pic: String?
    let cover: String?
    let viewAt: FlexibleInt?
    let duration: FlexibleInt?
    let owner: Owner?
    let authorName: String?
    let history: HistoryDetail?
    let kid: String?

    var displayBvid: String? { bvid ?? history?.bvid }
    var displayPic: String? { pic ?? cover }
    var displayAuthor: String? { owner?.name ?? authorName }
    var historyKid: String? {
        if let kid, !kid.isEmpty { return kid }
        if let oid = history?.oid?.value {
            let business = history?.business ?? "archive"
            return "\(business)_\(oid)"
        }
        return nil
    }
}

struct HistoryPage: Codable {
    let list: [HistoryEntry]?
}

struct FavoriteFolder: Codable, Identifiable {
    var id: Int { fid?.value ?? 0 }
    let fid: FlexibleInt?
    let title: String?
    let mediaCount: FlexibleInt?
    let cover: String?
    let intro: String?
    let attr: FlexibleInt?
}

struct FavoritePayload: Codable {
    let list: [FavoriteFolder]?
}

struct QRGenerateResult: Codable {
    let url: String?
    let qrcodeKey: String?
}

struct QRPollResult: Codable {
    let url: String?
    let refreshToken: String?
    let timestamp: FlexibleInt?
    let code: FlexibleInt?
    let message: String?
}

struct WBIKeys: Codable {
    let imgUrl: String?
    let subUrl: String?
}

struct NavInfo: Codable {
    let mid: FlexibleInt?
    let uname: String?
    let face: String?
    let vipType: FlexibleInt?
    let wbiImg: WBIKeys?
}

struct FingerprintInfo: Codable {
    let b3: String?
    let b4: String?
}