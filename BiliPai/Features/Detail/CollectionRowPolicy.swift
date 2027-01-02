import Foundation

/// 上游 video/ui/components/CollectionRow.kt 的 Swift 对照：视频合集展示行（合集名、当前集/总集数、播放中标记、沉浸式样式；按 bvid 或 cid 定位当前集）。
struct CollectionRowEpisode: Equatable {
    var bvid: String
    var cid: Int64
    var title: String
}

struct CollectionRowSpec: Equatable {
    var seasonTitle: String
    var currentIndex: Int
    var totalCount: Int
    var currentEpisodeLabel: String
    var isPlaying: Bool
    var isImmersive: Bool
    var showsRightArrow: Bool = true
}

func resolveCollectionCurrentEpisodeIndex(episodes: [CollectionRowEpisode], currentBvid: String, currentCid: Int64) -> Int {
    if let byBvid = episodes.firstIndex(where: { $0.bvid == currentBvid }) { return byBvid }
    if currentCid > 0, let byCid = episodes.firstIndex(where: { $0.cid == currentCid }) { return byCid }
    return -1
}

func resolveCollectionRowSpec(seasonTitle: String, episodes: [CollectionRowEpisode], currentBvid: String, currentCid: Int64, isPlaying: Bool, isImmersive: Bool) -> CollectionRowSpec {
    let index = resolveCollectionCurrentEpisodeIndex(episodes: episodes, currentBvid: currentBvid, currentCid: currentCid)
    let label = index >= 0 ? "第 \(index + 1)/\(episodes.count) 集" : "共 \(episodes.count) 集"
    return CollectionRowSpec(seasonTitle: seasonTitle, currentIndex: index, totalCount: episodes.count, currentEpisodeLabel: label, isPlaying: isPlaying, isImmersive: isImmersive)
}