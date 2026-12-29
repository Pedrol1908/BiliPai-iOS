import Foundation

// MARK: - 视频背景音乐（适配上游 ViewGrpcRepository / BgmInfo / BgmDetailData / BgmRecommendVideo）
struct BgmInfo: Codable, Identifiable {
    var id: String { musicId ?? musicTitle ?? UUID().uuidString }
    let musicId: String?
    let musicTitle: String?
    let jumpUrl: String?
    let actor: String?
    let coverUrl: String?
    let cover: String?
    let mvCover: String?

    var resolvedCoverUrl: String {
        for candidate in [coverUrl, cover, mvCover] {
            if let c = candidate, !c.isEmpty { return c }
        }
        return ""
    }

    func resolvedJumpURL(aid: Int, cid: Int) -> String {
        if let jumpUrl, !jumpUrl.isEmpty { return jumpUrl }
        guard let musicId, !musicId.isEmpty else { return "" }
        return "https://music.bilibili.com/h5/music-detail?music_id=\(musicId)&cid=\(cid)&aid=\(aid)&na_close_hide=1&isMulti=1"
    }
}

struct BgmArtist: Codable {
    let mid: FlexibleInt?
    let name: String?
    let face: String?
    let identity: String?
}

struct BgmDetailData: Codable {
    let originArtistList: String?
    let album: String?
    let musicSource: String?
    let musicPublish: String?
    let mvAid: FlexibleInt?
    let mvBvid: String?
    let mvCid: FlexibleInt?
    let wishListen: FlexibleBool?
    let artistsList: [BgmArtist]?
    let achievement: [String]?
    let musicRank: String?
    let recreationRank: String?
    let musicTitle: String?
    let originArtist: String?
    let mvCover: String?
    let wishCount: FlexibleInt?
    let musicShares: FlexibleInt?
    let listenPv: FlexibleInt?
    let musicHot: FlexibleInt?
}

struct BgmVideoLabel: Codable {
    let name: String?
}

struct BgmRecommendVideo: Codable, Identifiable {
    var id: String { (bvid ?? "") + "-\(cid?.value ?? 0)" }
    let aid: FlexibleInt?
    let bvid: String?
    let cid: FlexibleInt?
    let cover: String?
    let title: String?
    let mid: FlexibleInt?
    let upNickName: String?
    let play: FlexibleInt?
    let danmu: FlexibleInt?
    let duration: FlexibleInt?
    let label: String?
    let labelList: [BgmVideoLabel]?
}

struct BgmListPayload: Codable {
    let list: [BgmInfo]?
}

struct BgmRecommendPayload: Codable {
    let list: [BgmRecommendVideo]?
}
