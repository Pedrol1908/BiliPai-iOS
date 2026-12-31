import Foundation

/// 上游 PortraitDetailVideoListPolicy.kt 的 Swift 对照：竖屏详情相关视频列表优先稍后再看，否则推荐并过滤当前稿件。
struct PortraitRelatedVideo: Equatable {
    var aid: Int64 = 0
    var bvid: String = ""
    var title: String = ""
    var pic: String = ""
    var ownerMid: Int64 = 0
    var ownerName: String = ""
    var ownerFace: String = ""
    var view: Int = 0
    var danmaku: Int = 0
    var reply: Int = 0
    var like: Int = 0
    var coin: Int = 0
    var favorite: Int = 0
    var share: Int = 0
    var duration: Int = 0
    var pubdate: Int64 = 0
}

struct PortraitWatchLaterOwner: Equatable {
    var mid: Int64? = nil
    var name: String? = nil
    var face: String? = nil
}

struct PortraitWatchLaterStat: Equatable {
    var view: Int? = nil
    var danmaku: Int? = nil
    var reply: Int? = nil
    var like: Int? = nil
    var coin: Int? = nil
    var favorite: Int? = nil
    var share: Int? = nil
}

struct PortraitWatchLaterItem: Equatable {
    var aid: Int64? = nil
    var bvid: String? = nil
    var title: String? = nil
    var pic: String? = nil
    var owner: PortraitWatchLaterOwner? = nil
    var stat: PortraitWatchLaterStat? = nil
    var duration: Int? = nil
    var pubdate: Int64? = nil
}

struct PortraitDetailVideoList: Equatable {
    let title: String
    let videos: [PortraitRelatedVideo]
}

enum PortraitDetailVideoListPolicy {
    static func buildPortraitDetailVideoList(currentBvid: String, watchLaterVideos: [PortraitRelatedVideo], recommendationVideos: [PortraitRelatedVideo]) -> PortraitDetailVideoList {
        let watchLaterFiltered = watchLaterVideos.filter { $0.bvid != currentBvid }
        if !watchLaterFiltered.isEmpty { return PortraitDetailVideoList(title: "稍后再看", videos: watchLaterFiltered) }
        let recommendationFiltered = recommendationVideos.filter { $0.bvid != currentBvid }
        return PortraitDetailVideoList(title: "推荐视频", videos: recommendationFiltered)
    }

    static func toRelatedVideoFromWatchLater(_ item: PortraitWatchLaterItem) -> PortraitRelatedVideo? {
        let bvid = (item.bvid ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if bvid.isEmpty { return nil }
        return PortraitRelatedVideo(aid: item.aid ?? 0, bvid: bvid, title: item.title ?? "", pic: item.pic ?? "", ownerMid: item.owner?.mid ?? 0, ownerName: item.owner?.name ?? "", ownerFace: item.owner?.face ?? "", view: item.stat?.view ?? 0, danmaku: item.stat?.danmaku ?? 0, reply: item.stat?.reply ?? 0, like: item.stat?.like ?? 0, coin: item.stat?.coin ?? 0, favorite: item.stat?.favorite ?? 0, share: item.stat?.share ?? 0, duration: item.duration ?? 0, pubdate: item.pubdate ?? 0)
    }
}