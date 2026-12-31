import Foundation

struct BangumiRating: Codable {
    let score: FlexibleInt?
    let count: FlexibleInt?
}

struct BangumiEpisode: Codable, Identifiable {
    var id: Int { ep_id?.value ?? cid?.value ?? 0 }
    let ep_id: FlexibleInt?
    let aid: FlexibleInt?
    let bvid: String?
    let cid: FlexibleInt?
    let title: String?
    let long_title: String?
    let cover: String?
    let duration: FlexibleInt?
    let badge: String?
    let badge_type: FlexibleInt?
    let status: FlexibleInt?

    var displayTitle: String {
        if let long = long_title, !long.isEmpty { return long }
        return title ?? "第\(ep_id?.value ?? 0)话"
    }
}

struct BangumiSeasonDetail: Codable {
    let season_id: FlexibleInt?
    let media_id: FlexibleInt?
    let title: String?
    let cover: String?
    let evaluate: String?
    let rating: BangumiRating?
    let total: FlexibleInt?
    let is_follow: FlexibleInt?
    let episodes: [BangumiEpisode]?
}

struct BangumiSeasonPayload: Codable {
    let result: BangumiSeasonDetail?
}

struct BangumiPlayPayload: Codable {
    let code: Int?
    let message: String?
    let result: PlaybackSource?
}

struct TimelineEpisode: Codable, Identifiable {
    var id: Int { season_id?.value ?? episode_id?.value ?? 0 }
    let season_id: FlexibleInt?
    let episode_id: FlexibleInt?
    let title: String?
    let cover: String?
    let pub_index: String?
    let pub_ts: FlexibleInt?
}

struct TimelineDay: Codable, Identifiable {
    var id: String { date ?? UUID().uuidString }
    let date: String?
    let day_of_week: FlexibleInt?
    let episodes: [TimelineEpisode]?
}

struct TimelinePayload: Codable {
    let result: [TimelineDay]?
}