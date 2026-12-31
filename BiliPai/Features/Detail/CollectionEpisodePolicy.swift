import Foundation

/// 上游 video/ui/components/CollectionEpisodePolicy.kt 的 Swift 对照：合集当前集定位、懒列表索引、排序（正序/倒序/最近观看）与发布时间文案。
struct CollectionEpisodeItem: Equatable {
    let bvid: String
    let cid: Int64
    let aid: Int64
    let pubTimestamp: Int64?

    init(bvid: String, cid: Int64 = 0, aid: Int64 = 0, pubTimestamp: Int64? = nil) {
        self.bvid = bvid
        self.cid = cid
        self.aid = aid
        self.pubTimestamp = pubTimestamp
    }
}

struct CollectionEpisodeSection: Equatable {
    let seasonId: Int64
    let episodes: [CollectionEpisodeItem]

    init(seasonId: Int64 = 0, episodes: [CollectionEpisodeItem] = []) {
        self.seasonId = seasonId
        self.episodes = episodes
    }
}

func resolveCurrentCollectionEpisodeIndex(episodes: [CollectionEpisodeItem], currentBvid: String, currentCid: Int64) -> Int {
    if currentBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return -1 }
    if currentCid > 0, let exact = episodes.firstIndex(where: { $0.bvid == currentBvid && $0.cid == currentCid }) {
        return exact
    }
    return episodes.firstIndex(where: { $0.bvid == currentBvid }) ?? -1
}

func isCurrentCollectionEpisode(currentBvid: String, currentCid: Int64, episode: CollectionEpisodeItem) -> Bool {
    if episode.bvid != currentBvid { return false }
    return currentCid <= 0 || episode.cid <= 0 || episode.cid == currentCid
}

func resolveCurrentCollectionEpisodeLazyListIndex(sections: [CollectionEpisodeSection], currentBvid: String, currentCid: Int64) -> Int {
    if currentBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return -1 }
    var lazyIndex = 0
    for section in sections {
        lazyIndex += 1
        for episode in section.episodes {
            if isCurrentCollectionEpisode(currentBvid: currentBvid, currentCid: currentCid, episode: episode) { return lazyIndex }
            lazyIndex += 1
        }
    }
    return -1
}

private func episodesInPublishOrder(_ episodes: [CollectionEpisodeItem]) -> [CollectionEpisodeItem] {
    episodes.enumerated().sorted { lhs, rhs in
        let leftTime = lhs.element.pubTimestamp ?? Int64.max
        let rightTime = rhs.element.pubTimestamp ?? Int64.max
        if leftTime != rightTime { return leftTime < rightTime }
        return lhs.offset < rhs.offset
    }.map { $0.element }
}

func sortCollectionEpisodes(episodes: [CollectionEpisodeItem], sortMode: CollectionSortMode, currentBvid: String, currentCid: Int64) -> [CollectionEpisodeItem] {
    switch sortMode {
    case .ascending:
        return episodesInPublishOrder(episodes)
    case .descending:
        return Array(episodesInPublishOrder(episodes).reversed())
    case .recent:
        let currentIndex = resolveCurrentCollectionEpisodeIndex(episodes: episodes, currentBvid: currentBvid, currentCid: currentCid)
        guard episodes.indices.contains(currentIndex) else { return episodes }
        var ordered: [CollectionEpisodeItem] = [episodes[currentIndex]]
        for (index, episode) in episodes.enumerated() where index != currentIndex { ordered.append(episode) }
        return ordered
    }
}

func resolveCollectionSortLabel(sortMode: CollectionSortMode) -> String {
    switch sortMode {
    case .ascending: return "正序"
    case .descending: return "倒序"
    case .recent: return "最近"
    }
}

func resolveCollectionSubscriptionId(seasonId: Int64, sections: [CollectionEpisodeSection]) -> Int64 {
    if seasonId > 0 { return seasonId }
    return sections.first(where: { $0.seasonId > 0 })?.seasonId ?? 0
}

func resolveCurrentCollectionEpisodeAid(episodes: [CollectionEpisodeItem], currentBvid: String, currentCid: Int64) -> Int64 {
    if currentBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return 0 }
    if currentCid > 0, let exact = episodes.first(where: { $0.bvid == currentBvid && $0.cid == currentCid }) { return exact.aid }
    return episodes.first(where: { $0.bvid == currentBvid })?.aid ?? 0
}

func resolveCollectionEpisodePublishTimeText(episode: CollectionEpisodeItem, nowMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000), formatter: (Int64, Int64) -> String) -> String {
    guard let timestamp = episode.pubTimestamp else { return "" }
    let formatted = formatter(timestamp, nowMs).trimmingCharacters(in: .whitespacesAndNewlines)
    return formatted.isEmpty ? "" : "发布于 \(formatted)"
}