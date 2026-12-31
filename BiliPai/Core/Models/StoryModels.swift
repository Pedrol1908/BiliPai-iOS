import Foundation

struct StoryPlayerArgs: Codable {
    let aid: FlexibleInt?
    let cid: FlexibleInt?
    let bvid: String?
}

struct StoryDimension: Codable {
    let width: FlexibleInt?
    let height: FlexibleInt?
}

/// 上游 StoryApi.getStoryFeed 返回的竖屏条目（字段与普通 FeedItem 略有不同：cover / player_args / stat.aid）
struct StoryFeedItem: Codable {
    let id: FlexibleInt?
    let bvid: String?
    let title: String?
    let desc: String?
    let duration: FlexibleInt?
    let pubdate: FlexibleInt?
    let cover: String?
    let owner: Owner?
    let stat: StoryStat?
    let dimension: StoryDimension?
    let playerArgs: StoryPlayerArgs?

    func toFeedItem() -> FeedItem {
        FeedItem(bvid: bvid, aid: playerArgs?.aid ?? stat?.aid, cid: playerArgs?.cid,
                 title: title, pic: cover, desc: desc, duration: duration, pubdate: pubdate,
                 owner: owner,
                 stat: VideoStat(view: stat?.view, danmaku: stat?.danmaku, reply: stat?.reply,
                                 like: stat?.like, coin: stat?.coin, favorite: stat?.favorite, share: stat?.share))
    }
}

struct StoryStat: Codable {
    let aid: FlexibleInt?
    let view: FlexibleInt?
    let danmaku: FlexibleInt?
    let reply: FlexibleInt?
    let like: FlexibleInt?
    let coin: FlexibleInt?
    let favorite: FlexibleInt?
    let share: FlexibleInt?
}

struct StoryFeedPayload: Codable {
    let items: [StoryFeedItem]?
}
