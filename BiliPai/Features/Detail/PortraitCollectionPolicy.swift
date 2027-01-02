import Foundation

/// 上游 video/ui/pager/PortraitCollectionPolicy.kt 的 Swift 对照：竖屏沉浸式合集/分 P 邻项解析、入口合集激活判定与播放信息匹配。
struct PortraitCollectionPage: Equatable {
    var cid: Int64 = 0
    var page: Int = 1
    var part: String = ""
    var duration: Int64 = 0
}

struct PortraitCollectionEpisode: Equatable {
    var bvid: String = ""
    var aid: Int64 = 0
    var cid: Int64 = 0
    var title: String = ""
    var cover: String = ""
    var duration: Int64 = 0
    var pubdate: Int64 = 0
}

struct PortraitCollectionSeason: Equatable {
    var id: Int64 = 0
    var title: String = ""
    var cover: String = ""
    var episodes: [PortraitCollectionEpisode] = []
}

struct PortraitCollectionInfo: Equatable {
    var aid: Int64 = 0
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var pic: String = ""
    var ownerName: String = ""
    var duration: Int64 = 0
    var pubdate: Int64 = 0
    var pages: [PortraitCollectionPage] = []
    var ugcSeason: PortraitCollectionSeason? = nil
}

struct PortraitCollectionItem: Equatable {
    var aid: Int64 = 0
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var cover: String = ""
    var ownerName: String = ""
    var duration: Int64 = 0
    var pubdate: Int64 = 0
    var isSeasonEpisode: Bool = false
}

struct PortraitCollectionNeighbors: Equatable {
    var previous: [PortraitCollectionItem] = []
    var followUps: [PortraitCollectionItem] = []
}

func shouldExpandPortraitSeasonQueue(currentBvid: String, initialEntryBvid: String, seasonId: Int64?, activatedSeasonIds: Set<Int64>) -> Bool {
    let normalizedCurrent = currentBvid.trimmingCharacters(in: .whitespacesAndNewlines)
    let normalizedInitial = initialEntryBvid.trimmingCharacters(in: .whitespacesAndNewlines)
    if !normalizedCurrent.isEmpty && normalizedCurrent == normalizedInitial { return true }
    guard let seasonId = seasonId, seasonId > 0 else { return false }
    return activatedSeasonIds.contains(seasonId)
}

/// 仅在当前合集属于入口合集或用户主动选集激活的合集时，才允许竖屏自动续播与下一集卡片接管为合集连播。
func resolvePortraitActiveSeasonPlaybackInfo(lastLoadedCollectionInfo: PortraitCollectionInfo?, currentPlayingBvid: String?, currentPlayingCid: Int64, initialEntryBvid: String, activatedSeasonIds: Set<Int64>, isExternalPlaylist: Bool) -> PortraitCollectionInfo? {
    if isExternalPlaylist { return nil }
    guard var info = lastLoadedCollectionInfo else { return nil }
    if info.bvid != currentPlayingBvid || info.ugcSeason == nil { return nil }
    let includeSeason = shouldExpandPortraitSeasonQueue(currentBvid: info.bvid, initialEntryBvid: initialEntryBvid, seasonId: info.ugcSeason?.id, activatedSeasonIds: activatedSeasonIds)
    if !includeSeason { return nil }
    info.cid = currentPlayingCid
    return info
}

private func toPortraitMultiPageItem(info: PortraitCollectionInfo, page: PortraitCollectionPage) -> PortraitCollectionItem {
    let partTitle = page.part.isEmpty ? "P\(max(page.page, 1))" : page.part
    return PortraitCollectionItem(aid: info.aid, bvid: info.bvid, cid: page.cid, title: partTitle, cover: info.pic, ownerName: info.ownerName, duration: max(page.duration, 0), pubdate: info.pubdate, isSeasonEpisode: false)
}

private func toPortraitSeasonEpisodeItem(episode: PortraitCollectionEpisode, season: PortraitCollectionSeason, fallbackOwner: String, fallbackPic: String) -> PortraitCollectionItem {
    let bvid = !episode.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? episode.bvid : (episode.aid > 0 ? "av\(episode.aid)" : "")
    return PortraitCollectionItem(aid: episode.aid, bvid: bvid, cid: episode.cid, title: episode.title.isEmpty ? season.title : episode.title, cover: episode.cover.isEmpty ? (season.cover.isEmpty ? fallbackPic : season.cover) : episode.cover, ownerName: fallbackOwner, duration: max(episode.duration, 0), pubdate: episode.pubdate, isSeasonEpisode: true)
}

/// 多 P 分集优先于跨入相邻 UGC 剧集；剧集顺序可倒序。
func resolvePortraitCollectionNeighbors(info: PortraitCollectionInfo, currentCid: Int64? = nil, enabled: Bool = true, reverseSeason: Bool = false, includeSeason: Bool = true) -> PortraitCollectionNeighbors {
    if !enabled { return PortraitCollectionNeighbors() }
    let cid = currentCid ?? info.cid
    let validPages = info.pages.filter { $0.cid > 0 }
    var previousPages: [PortraitCollectionItem] = []
    var nextPages: [PortraitCollectionItem] = []
    if validPages.count > 1 {
        var currentPageIndex = validPages.firstIndex { $0.cid == cid }
        if currentPageIndex == nil { currentPageIndex = validPages.firstIndex { $0.cid == info.cid } ?? 0 }
        let index = currentPageIndex ?? 0
        previousPages = validPages[..<index].map { toPortraitMultiPageItem(info: info, page: $0) }
        nextPages = validPages[(index + 1)...].map { toPortraitMultiPageItem(info: info, page: $0) }
    }
    let season = includeSeason ? info.ugcSeason : nil
    var previousSeason: [PortraitCollectionItem] = []
    var nextSeason: [PortraitCollectionItem] = []
    if let season = season {
        var ordered = season.episodes.filter { !$0.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || $0.aid > 0 }
        if reverseSeason { ordered.reverse() }
        let currentBvid = info.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        let currentIndex = ordered.firstIndex { episode in
            let episodeBvid = !episode.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? episode.bvid.trimmingCharacters(in: .whitespacesAndNewlines) : (episode.aid > 0 ? "av\(episode.aid)" : "")
            return (!currentBvid.isEmpty && episodeBvid == currentBvid) || (cid > 0 && episode.cid == cid)
        }
        if let index = currentIndex {
            previousSeason = ordered[..<index].map { toPortraitSeasonEpisodeItem(episode: $0, season: season, fallbackOwner: info.ownerName, fallbackPic: info.pic) }
            nextSeason = ordered[(index + 1)...].map { toPortraitSeasonEpisodeItem(episode: $0, season: season, fallbackOwner: info.ownerName, fallbackPic: info.pic) }
        }
    }
    return PortraitCollectionNeighbors(previous: previousSeason + previousPages, followUps: nextPages + nextSeason)
}