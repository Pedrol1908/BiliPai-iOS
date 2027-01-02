import Foundation

/// 上游 space/SpacePlaybackPolicy.kt 的 Swift 对照：空间收藏管理权限、合集是否还有更多、空间视频外部播放列表与观看定位。
enum SpaceCollectionDetailType: String, Equatable {
    case season = "season"
    case series = "series"
    case favorite = "favorite"
    case favoriteSeason = "favorite_season"
    case favoriteRandomAll = "favorite_random_all"

    static func fromRaw(_ raw: String) -> SpaceCollectionDetailType? {
        SpaceCollectionDetailType(rawValue: raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased())
    }
}

func canCopySpaceFavoriteResources(type: String, accountMid: Int64?) -> Bool {
    type == SpaceCollectionDetailType.favorite.rawValue && (accountMid ?? 0) > 0
}

func canManageSpaceFavoriteResources(type: String, ownerMid: Int64, accountMid: Int64?) -> Bool {
    canCopySpaceFavoriteResources(type: type, accountMid: accountMid) && ownerMid > 0 && ownerMid == accountMid
}

func resolveSpaceCollectionHasMore(type: String, pageItemCount: Int, favoriteHasMore: Bool = false) -> Bool {
    switch type {
    case SpaceCollectionDetailType.favorite.rawValue, SpaceCollectionDetailType.favoriteSeason.rawValue, SpaceCollectionDetailType.favoriteRandomAll.rawValue:
        return favoriteHasMore
    default:
        return pageItemCount >= 30
    }
}

struct SpaceCollectionDetailRequest: Equatable {
    let type: SpaceCollectionDetailType
    let id: Int64
    let mid: Int64
    let title: String
}

struct SpaceWatchProgress: Equatable {
    let bvid: String
    let cid: Int64
    let title: String
    let progressSec: Int
    let durationSec: Int
    let viewAt: Int64
}

struct SpaceWatchLocateEntry: Equatable {
    let bvid: String
    let label: String
    let history: SpaceWatchProgress?
}

struct SpaceVideoItemInput: Equatable {
    let bvid: String
    var title: String = ""
    var pic: String = ""
    var author: String = ""
    var length: String = ""
    var play: Int = 0
    var comment: Int = 0
    var created: Int64 = 0
    var aid: Int64? = nil

    init(bvid: String, title: String = "", pic: String = "", author: String = "", length: String = "", play: Int = 0, comment: Int = 0, created: Int64 = 0, aid: Int64? = nil) {
        self.bvid = bvid
        self.title = title
        self.pic = pic
        self.author = author
        self.length = length
        self.play = play
        self.comment = comment
        self.created = created
        self.aid = aid
    }
}

struct SpacePlaylistItem: Equatable {
    let bvid: String
    let title: String
    let cover: String
    let owner: String
    let duration: Int
    let playCount: Int64?
    let commentCount: Int64?
    let publishedAt: Int64?
}

struct SpaceExternalPlaylist: Equatable {
    let playlistItems: [SpacePlaylistItem]
    let startIndex: Int
}

func parseSpaceVideoLengthToSeconds(_ length: String) -> Int {
    let parts = length.split(separator: ":").map { Int($0.trimmingCharacters(in: .whitespaces)) ?? 0 }
    if parts.isEmpty { return 0 }
    return parts.reduce(0) { $0 * 60 + max($1, 0) }
}

func buildExternalPlaylistFromSpaceVideos(videos: [SpaceVideoItemInput], clickedBvid: String? = nil, sortByPublishTime: Bool = true) -> SpaceExternalPlaylist? {
    if videos.isEmpty { return nil }
    let orderedVideos: [SpaceVideoItemInput]
    if sortByPublishTime {
        orderedVideos = videos.sorted { a, b in
            let ta = a.created > 0 ? a.created : Int64.max
            let tb = b.created > 0 ? b.created : Int64.max
            return ta < tb
        }
    } else {
        orderedVideos = videos
    }
    let playlistItems = orderedVideos.map { video in
        SpacePlaylistItem(
            bvid: video.bvid,
            title: video.title,
            cover: video.pic,
            owner: video.author,
            duration: parseSpaceVideoLengthToSeconds(video.length),
            playCount: video.play >= 0 ? Int64(video.play) : nil,
            commentCount: video.comment >= 0 ? Int64(video.comment) : nil,
            publishedAt: video.created > 0 ? video.created : nil
        )
    }
    var startIndex = 0
    if let clicked = clickedBvid?.trimmingCharacters(in: .whitespacesAndNewlines), !clicked.isEmpty,
       let index = playlistItems.firstIndex(where: { $0.bvid == clicked }) {
        startIndex = index
    }
    return SpaceExternalPlaylist(playlistItems: playlistItems, startIndex: startIndex)
}

func resolveSpacePlayAllStartTarget(videos: [SpaceVideoItemInput]) -> String? {
    videos.first?.bvid
}

func resolveSpaceWatchLocateEntry(playedVideoBvid: String?, lastWatchedVideo: SpaceWatchProgress?, progressByBvid: [String: SpaceWatchProgress]) -> SpaceWatchLocateEntry? {
    if let played = playedVideoBvid?.trimmingCharacters(in: .whitespacesAndNewlines), !played.isEmpty {
        return SpaceWatchLocateEntry(bvid: played, label: "刚刚看过", history: progressByBvid[played])
    }
    guard let last = lastWatchedVideo else { return nil }
    return SpaceWatchLocateEntry(bvid: last.bvid, label: "上次观看", history: last)
}