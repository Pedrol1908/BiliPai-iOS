import Foundation

struct BangumiRating: Codable {
    let score: FlexibleInt?
    let count: FlexibleInt?
}

struct BangumiEpisode: Codable, Identifiable {
    var id: Int { ep_id?.value ?? cid?.value ?? 0 }
    let ep_id: FlexibleInt?
    let cid: FlexibleInt?
    let title: String?
    let cover: String?
    let duration: FlexibleInt?
}

struct BangumiSeasonDetail: Codable {
    let season_id: FlexibleInt?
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