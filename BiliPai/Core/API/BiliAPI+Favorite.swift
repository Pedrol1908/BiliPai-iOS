import Foundation

struct FavUpper: Codable {
    let mid: FlexibleInt?
    let name: String?
    let face: String?
}

struct FavCntInfo: Codable {
    let play: FlexibleInt?
    let danmaku: FlexibleInt?
    let collect: FlexibleInt?
}

struct FavMedia: Codable, Identifiable {
    var id: String { bvid ?? "\(aid?.value ?? 0)" }
    let bvid: String?
    let aid: FlexibleInt?
    let title: String?
    let cover: String?
    let duration: FlexibleInt?
    let upper: FavUpper?
    let cnt_info: FavCntInfo?
    let pubtime: FlexibleInt?

    func toFeedItem() -> FeedItem {
        FeedItem(bvid: bvid, aid: aid, cid: nil, title: title, pic: cover, desc: nil,
                 duration: duration, pubdate: pubtime,
                 owner: Owner(mid: upper?.mid, name: upper?.name, face: upper?.face),
                 stat: VideoStat(view: cnt_info?.play, danmaku: cnt_info?.danmaku, reply: nil, like: nil, coin: nil, favorite: cnt_info?.collect, share: nil))
    }
}

struct FavMediaPayload: Codable {
    let medias: [FavMedia]?
    let has_more: FlexibleInt?
}

extension BiliAPI {
    func favoriteMedias(folderID: Int, page: Int = 1) async throws -> (items: [FeedItem], hasMore: Bool) {
        let payload: FavMediaPayload = try await transport.request("/x/v3/fav/resource/list", params: [
            ("media_id", "\(folderID)"), ("pn", "\(page)"), ("ps", "20"), ("platform", "web")
        ])
        return ((payload.medias ?? []).map { $0.toFeedItem() }, (payload.has_more?.value ?? 0) != 0)
    }
}
