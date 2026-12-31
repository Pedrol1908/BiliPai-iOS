import Foundation

// MARK: - 分区 / 关注流 / AI 总结
struct RegionPayload: Codable {
    let archives: [FeedItem]?
}

struct FollowFeedItem: Codable {
    let title: String?
    let cover: String?
    let author_name: String?
    let author_face: String?
    let author_mid: FlexibleInt?
    let pubdate: FlexibleInt?
    let duration: FlexibleInt?
    let bvid: String?
    let aid: FlexibleInt?
    let cid: FlexibleInt?
    let view: FlexibleInt?

    func toFeedItem() -> FeedItem {
        FeedItem(bvid: bvid, aid: aid, cid: cid, title: title, pic: cover, desc: nil,
                 duration: duration, pubdate: pubdate,
                 owner: Owner(mid: author_mid, name: author_name, face: author_face),
                 stat: VideoStat(view: view, danmaku: nil, reply: nil, like: nil, coin: nil, favorite: nil, share: nil))
    }
}

struct FollowFeedPayload: Codable {
    let list: [FollowFeedItem]?
}

struct AISummaryOutline: Codable, Identifiable {
    var id: String { title ?? UUID().uuidString }
    let title: String?
    let timestamp: FlexibleInt?
    let part_outline: [AISummaryPart]?
}

struct AISummaryPart: Codable, Identifiable {
    var id: String { content ?? UUID().uuidString }
    let timestamp: FlexibleInt?
    let content: String?
}

struct AISummaryModelResult: Codable {
    let summary: String?
    let outline: [AISummaryOutline]?
}

struct AISummaryData: Codable {
    let code: FlexibleInt?
    let model_result: AISummaryModelResult?
}

struct AISummaryPayload: Codable {
    let data: AISummaryData?
}

struct VideoPartition: Identifiable {
    let id: Int
    let name: String
    let icon: String
    static let all: [VideoPartition] = [
        VideoPartition(id: 1, name: "动画", icon: "sparkles.tv"),
        VideoPartition(id: 3, name: "音乐", icon: "music.note"),
        VideoPartition(id: 4, name: "游戏", icon: "gamecontroller"),
        VideoPartition(id: 36, name: "知识", icon: "book"),
        VideoPartition(id: 188, name: "科技", icon: "cpu"),
        VideoPartition(id: 234, name: "运动", icon: "figure.run"),
        VideoPartition(id: 223, name: "汽车", icon: "car"),
        VideoPartition(id: 160, name: "生活", icon: "house"),
        VideoPartition(id: 211, name: "美食", icon: "fork.knife"),
        VideoPartition(id: 217, name: "动物", icon: "pawprint"),
        VideoPartition(id: 119, name: "鬼畜", icon: "waveform"),
        VideoPartition(id: 155, name: "时尚", icon: "tshirt"),
        VideoPartition(id: 5, name: "娱乐", icon: "star"),
        VideoPartition(id: 181, name: "影视", icon: "film"),
        VideoPartition(id: 177, name: "纪录片", icon: "globe"),
        VideoPartition(id: 23, name: "电影", icon: "video"),
        VideoPartition(id: 11, name: "电视剧", icon: "tv"),
    ]
}