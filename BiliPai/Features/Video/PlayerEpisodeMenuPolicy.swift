import Foundation

/// 上游 video/ui/components/PlayerEpisodeMenuPolicy.kt 的 Swift 对照：详情/音频/播放器选集菜单投影、分组、元数据文案与浮窗定位。
struct PlayerEpisodeMenuPage: Equatable {
    var page: Int = 0
    var cid: Int64 = 0
    var duration: Int64 = 0
    var part: String = ""
    var firstFrame: String = ""
}

struct PlayerEpisodeMenuEpisode: Equatable {
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var cover: String = ""
    var duration: Int64 = 0
    var pubdate: Int64 = 0
    var viewCount: Int64? = nil
    var danmakuCount: Int64? = nil
    var pages: [PlayerEpisodeMenuPage] = []
}

struct PlayerEpisodeMenuSectionInput: Equatable {
    var title: String = ""
    var episodes: [PlayerEpisodeMenuEpisode] = []
}

struct PlayerEpisodeMenuSeason: Equatable {
    var cover: String = ""
    var sections: [PlayerEpisodeMenuSectionInput] = []
}

enum PlayerEpisodeMenuTarget: Equatable {
    case part(pageIndex: Int)
    case episode(PlayerEpisodeMenuEpisode)
}

struct PlayerEpisodeMenuEntry: Equatable {
    var indexLabel: String
    var title: String
    var durationSeconds: Int64
    var target: PlayerEpisodeMenuTarget
    var cover: String = ""
    var pubdateSeconds: Int64 = 0
    var viewCount: Int64? = nil
    var danmakuCount: Int64? = nil
}

struct PlayerEpisodeMenuSection: Equatable {
    var title: String
    var entries: [PlayerEpisodeMenuEntry]
}

struct PlayerEpisodeMenuContent: Equatable {
    var sections: [PlayerEpisodeMenuSection]
    var currentSectionIndex: Int = -1
    var currentEntryIndex: Int = -1
}

/// Shared projection for detail, audio-mode and player episode menus.
func resolvePlayerEpisodeMenuContent(pages: [PlayerEpisodeMenuPage], currentPageIndex: Int, ugcSeason: PlayerEpisodeMenuSeason?, currentBvid: String, currentCid: Int64) -> PlayerEpisodeMenuContent {
    if pages.count > 1 {
        let entries = pages.enumerated().map { index, page in
            PlayerEpisodeMenuEntry(indexLabel: "P\(page.page > 0 ? page.page : index + 1)", title: page.part.isEmpty ? "第\(index + 1)P" : page.part, durationSeconds: page.duration, target: .part(pageIndex: index), cover: page.firstFrame)
        }
        let section = PlayerEpisodeMenuSection(title: "选集", entries: entries)
        return PlayerEpisodeMenuContent(sections: [section], currentSectionIndex: pages.indices.contains(currentPageIndex) ? 0 : -1, currentEntryIndex: pages.indices.contains(currentPageIndex) ? currentPageIndex : -1)
    }
    var sections: [PlayerEpisodeMenuSection] = []
    for (sectionIndex, section) in (ugcSeason?.sections ?? []).enumerated() where !section.episodes.isEmpty {
        var entries: [PlayerEpisodeMenuEntry] = []
        for (episodeIndex, episode) in section.episodes.enumerated() {
            let title: String = {
                let t = episode.title.isEmpty ? episode.title : episode.title
                let trimmed = t.trimmingCharacters(in: .whitespacesAndNewlines)
                return trimmed.isEmpty ? "第\(episodeIndex + 1)集" : trimmed
            }()
            let seasonCover = ugcSeason?.cover ?? ""
            let arcCover = episode.cover.isEmpty ? seasonCover : episode.cover
            if episode.pages.isEmpty {
                entries.append(PlayerEpisodeMenuEntry(indexLabel: "\(episodeIndex + 1)", title: title, durationSeconds: episode.duration, target: .episode(episode), cover: arcCover, pubdateSeconds: episode.pubdate, viewCount: episode.viewCount, danmakuCount: episode.danmakuCount))
            } else {
                for (partIndex, page) in episode.pages.enumerated() {
                    let partNumber = page.page > 0 ? page.page : partIndex + 1
                    let indexLabel = episode.pages.count > 1 ? "\(episodeIndex + 1) · P\(partNumber)" : "\(episodeIndex + 1)"
                    let partTitle = page.part.isEmpty ? "第\(partNumber)P" : page.part
                    let entryTitle = episode.pages.count > 1 ? "\(title) · \(partTitle)" : title
                    let cover = page.firstFrame.isEmpty ? arcCover : page.firstFrame
                    var episodeTarget = episode
                    if page.cid > 0 && page.cid != episode.cid { episodeTarget.cid = page.cid }
                    entries.append(PlayerEpisodeMenuEntry(indexLabel: indexLabel, title: entryTitle, durationSeconds: page.duration, target: .episode(episodeTarget), cover: cover, pubdateSeconds: episode.pubdate, viewCount: episode.viewCount, danmakuCount: episode.danmakuCount))
                }
            }
        }
        sections.append(PlayerEpisodeMenuSection(title: section.title.isEmpty ? "分区 \(sectionIndex + 1)" : section.title, entries: entries))
    }
    func findCurrent(exactPart: Bool) -> PlayerEpisodeMenuContent? {
        if currentBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
        for (sectionIndex, section) in sections.enumerated() {
            for (entryIndex, entry) in section.entries.enumerated() {
                guard case .episode(let episode) = entry.target else { continue }
                if episode.bvid == currentBvid && (!exactPart || episode.cid == currentCid) {
                    return PlayerEpisodeMenuContent(sections: sections, currentSectionIndex: sectionIndex, currentEntryIndex: entryIndex)
                }
            }
        }
        return nil
    }
    if currentCid > 0, let exact = findCurrent(exactPart: true) { return exact }
    if let fallback = findCurrent(exactPart: false) { return fallback }
    return PlayerEpisodeMenuContent(sections: sections)
}

/// 合集中同一剧集的分 P 归为一组，避免重复封面。
func groupPlayerEpisodeEntries(_ entries: [PlayerEpisodeMenuEntry]) -> [[PlayerEpisodeMenuEntry]] {
    var groups: [[PlayerEpisodeMenuEntry]] = []
    var previousEpisode: PlayerEpisodeMenuEpisode? = nil
    for entry in entries {
        var episode: PlayerEpisodeMenuEpisode? = nil
        if case .episode(let value) = entry.target { episode = value }
        if let current = episode, let previous = previousEpisode, current.bvid == previous.bvid && current.pages.isEmpty == previous.pages.isEmpty {
            groups[groups.count - 1].append(entry)
        } else {
            groups.append([entry])
        }
        previousEpisode = episode
    }
    return groups
}

/// 剧集行元数据：发布日期 · 播放 · 弹幕；无任何已知信息时返回 null。
func buildPlayerEpisodeMetadataText(pubdateSeconds: Int64, viewCount: Int64?, danmakuCount: Int64?, statFormatter: (Int64) -> String = { String($0) }) -> String? {
    var parts: [String] = []
    if pubdateSeconds > 0 {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        parts.append(formatter.string(from: Date(timeIntervalSince1970: Double(pubdateSeconds))))
    }
    if let viewCount = viewCount, viewCount >= 0 { parts.append(statFormatter(viewCount) + "播放") }
    if let danmakuCount = danmakuCount, danmakuCount >= 0 { parts.append(statFormatter(danmakuCount) + "弹幕") }
    return parts.isEmpty ? nil : parts.joined(separator: " · ")
}

struct PlayerPanelRect: Equatable {
    var left: Int
    var top: Int
    var right: Int
    var bottom: Int
    var width: Int { right - left }
    var height: Int { bottom - top }
}

struct PlayerPanelSize: Equatable {
    var width: Int
    var height: Int
}

/// 弹窗按实际可用窗口与测量尺寸定位，不能假定它与播放器宿主窗口一样大。
func resolvePlayerPanelPopupPosition(bounds: PlayerPanelRect, windowSize: PlayerPanelSize, popupContentSize: PlayerPanelSize, bottomAligned: Bool = false) -> (x: Int, y: Int) {
    let maxX = max(windowSize.width - popupContentSize.width, 0)
    let x = min(max(bounds.right - popupContentSize.width, 0), maxX)
    let rawY = bottomAligned ? bounds.bottom - popupContentSize.height : bounds.top
    let maxY = max(windowSize.height - popupContentSize.height, 0)
    let y = min(max(rawY, 0), maxY)
    return (x, y)
}

/// Window coordinates. Inline panels occupy detail space, never the playing video.
func resolvePlayerPanelBounds(safe: PlayerPanelRect, player: PlayerPanelRect?, isFullscreen: Bool, landscape: Bool, maxSideWidth: Int, maxBottomHeight: Int? = nil) -> PlayerPanelRect {
    if !isFullscreen, let player = player {
        if landscape && player.right < safe.right {
            let left = min(max(player.right, safe.left), safe.right)
            if left < safe.right { return PlayerPanelRect(left: left, top: safe.top, right: safe.right, bottom: safe.bottom) }
        }
        if !landscape && player.bottom < safe.bottom {
            let heightLimit = maxBottomHeight.map { min(max($0, 0), safe.height) } ?? safe.height
            let top = min(max(max(player.bottom, safe.bottom - heightLimit), safe.top), safe.bottom)
            if top < safe.bottom { return PlayerPanelRect(left: safe.left, top: top, right: safe.right, bottom: safe.bottom) }
        }
    }
    if landscape {
        let width = min(safe.width / 2, max(maxSideWidth, 0))
        return PlayerPanelRect(left: safe.right - width, top: safe.top, right: safe.right, bottom: safe.bottom)
    }
    let height = min(Int(Double(safe.height) * 0.7), maxBottomHeight.map { min(max($0, 0), safe.height) } ?? safe.height)
    return PlayerPanelRect(left: safe.left, top: safe.bottom - height, right: safe.right, bottom: safe.bottom)
}