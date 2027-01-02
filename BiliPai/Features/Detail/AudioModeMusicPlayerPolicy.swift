import Foundation

/// 上游 video/screen/AudioModeMusicPlayer.kt 的 Swift 对照：听视频模式（曲目标题回退分 P 名、分享用视频原标题、『标题 - 歌手』解析、播放队列展开（分 P/相关推荐/外部歌单分 P 子项与当前索引解析））。
struct AudioModePageSpec: Equatable {
    let cid: Int64
    let page: Int
    let part: String
}

struct AudioModePlaylistItemSpec: Equatable {
    let bvid: String
    let cid: Int64
    let title: String
    let owner: String
    let cover: String
    let isLocalAudio: Bool
}

struct AudioModeInfoSpec: Equatable {
    let bvid: String
    let cid: Int64
    let title: String
    let ownerName: String
    let pic: String
    let pages: [AudioModePageSpec]
}

struct AudioModeRelatedSpec: Equatable {
    let bvid: String
    let cid: Int64
    let title: String
    let ownerName: String
    let pic: String
}

struct AudioModeQueueItemSpec: Equatable {
    let stableId: String
    let title: String
    let artist: String
    let coverUrl: String
    let badgeText: String?
    let isSubItem: Bool
}

struct AudioModeDisplayQueueEntrySpec: Equatable {
    let playlistIndex: Int
    let pageIndex: Int?
    let bvid: String
    let cid: Int64
    let isSubItem: Bool
}

struct AudioModeDisplayQueueSpec: Equatable {
    let items: [AudioModeQueueItemSpec]
    let entries: [AudioModeDisplayQueueEntrySpec]
    let currentIndex: Int
    let hasExpandedExternalSubItems: Bool
}

struct AudioModeLyricMetadataSpec: Equatable {
    let title: String
    let artist: String
}

func resolveAudioModeTrackTitleSpec(videoTitle: String, currentCid: Int64, pages: [AudioModePageSpec]) -> String {
    if pages.count <= 1 && !videoTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return videoTitle }
    if let match = pages.first(where: { $0.cid == currentCid }), !match.part.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        return match.part
    }
    return videoTitle
}

func resolveAudioModeShareTitleSpec(videoTitle: String, displayTitle: String) -> String {
    let trimmedVideo = videoTitle.trimmingCharacters(in: .whitespacesAndNewlines)
    if !trimmedVideo.isEmpty { return trimmedVideo }
    return displayTitle.trimmingCharacters(in: .whitespacesAndNewlines)
}

func resolveAudioModeLyricMetadataSpec(trackTitle: String, fallbackArtist: String) -> AudioModeLyricMetadataSpec {
    let pattern = "^\\s*(?:P?\\d{1,4}\\s*[.、:：_-]\\s*)?(.+?)\\s+[-–—]\\s+(.+?)\\s*$"
    if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) {
        let ns = trackTitle as NSString
        let full = NSRange(location: 0, length: ns.length)
        if let m = regex.firstMatch(in: trackTitle, options: [], range: full), m.numberOfRanges >= 3 {
            let titleRaw = ns.substring(with: m.range(at: 1)).trimmingCharacters(in: .whitespacesAndNewlines)
            let artistRaw = ns.substring(with: m.range(at: 2)).trimmingCharacters(in: .whitespacesAndNewlines)
            return AudioModeLyricMetadataSpec(title: titleRaw.isEmpty ? trackTitle : titleRaw, artist: artistRaw.isEmpty ? fallbackArtist : artistRaw)
        }
    }
    return AudioModeLyricMetadataSpec(title: trackTitle, artist: fallbackArtist)
}

func buildAudioModeDisplayQueueSpec(playlist: [AudioModePlaylistItemSpec], playlistIndex: Int, info: AudioModeInfoSpec, displayTitle: String, related: [AudioModeRelatedSpec], localBadgeText: String = "本地", isLocalAudioBvid: Bool = false) -> AudioModeDisplayQueueSpec {
    if playlist.isEmpty {
        if info.pages.count > 1 {
            let items = info.pages.map { page -> AudioModeQueueItemSpec in
                let title = page.part.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "\(displayTitle) P\(page.page)" : page.part
                let badge: String? = page.page > 0 ? "P\(page.page)" : nil
                return AudioModeQueueItemSpec(stableId: "video:\(info.bvid):\(page.cid)", title: title, artist: info.ownerName, coverUrl: info.pic, badgeText: badge, isSubItem: false)
            }
            let entries = info.pages.enumerated().map { idx, page in
                AudioModeDisplayQueueEntrySpec(playlistIndex: -1, pageIndex: idx, bvid: info.bvid, cid: page.cid, isSubItem: false)
            }
            let currentIdx = info.pages.firstIndex(where: { $0.cid == info.cid }) ?? 0
            return AudioModeDisplayQueueSpec(items: items, entries: entries, currentIndex: currentIdx, hasExpandedExternalSubItems: false)
        }
        if !related.isEmpty {
            let currentItem = AudioModeQueueItemSpec(stableId: "video:\(info.bvid):\(info.cid)", title: displayTitle, artist: info.ownerName, coverUrl: info.pic, badgeText: nil, isSubItem: false)
            let tail = related.prefix(10).map { rel in
                AudioModeQueueItemSpec(stableId: "video:\(rel.bvid):\(rel.cid)", title: rel.title, artist: rel.ownerName, coverUrl: rel.pic, badgeText: nil, isSubItem: false)
            }
            let entries = [AudioModeDisplayQueueEntrySpec(playlistIndex: -1, pageIndex: nil, bvid: info.bvid, cid: info.cid, isSubItem: false)] + related.prefix(10).map { rel in
                AudioModeDisplayQueueEntrySpec(playlistIndex: -1, pageIndex: nil, bvid: rel.bvid, cid: rel.cid, isSubItem: false)
            }
            return AudioModeDisplayQueueSpec(items: [currentItem] + tail, entries: entries, currentIndex: 0, hasExpandedExternalSubItems: false)
        }
        let singleItem = AudioModeQueueItemSpec(stableId: "video:\(info.bvid):\(info.cid)", title: displayTitle, artist: info.ownerName, coverUrl: info.pic, badgeText: isLocalAudioBvid ? localBadgeText : nil, isSubItem: false)
        let singleEntry = AudioModeDisplayQueueEntrySpec(playlistIndex: -1, pageIndex: nil, bvid: info.bvid, cid: info.cid, isSubItem: false)
        return AudioModeDisplayQueueSpec(items: [singleItem], entries: [singleEntry], currentIndex: 0, hasExpandedExternalSubItems: false)
    }
    let canExpandCurrentPages = info.pages.count > 1 && playlist.filter { $0.bvid == info.bvid }.count == 1
    var occurrences: [String: Int] = [:]
    var items: [AudioModeQueueItemSpec] = []
    var entries: [AudioModeDisplayQueueEntrySpec] = []
    var hasExpandedExternalSubItems = false
    var resolvedCurrentIndex = -1
    for (idx, item) in playlist.enumerated() {
        if canExpandCurrentPages && item.bvid == info.bvid {
            hasExpandedExternalSubItems = playlist.count > 1
            let trimmedCover = item.cover.trimmingCharacters(in: .whitespacesAndNewlines)
            let itemCover = trimmedCover.isEmpty ? info.pic : item.cover
            let subtitleParts = [info.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : info.title, info.ownerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : info.ownerName].compactMap { $0 }
            let joined = subtitleParts.joined(separator: " · ")
            let subtitle = joined.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? item.owner : joined
            for (pageIdx, page) in info.pages.enumerated() {
                let displayPosition = items.count
                let pageTitle: String
                if !page.part.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    pageTitle = page.part
                } else if pageIdx == 0 {
                    pageTitle = info.title
                } else {
                    pageTitle = "P\(pageIdx + 1)"
                }
                items.append(AudioModeQueueItemSpec(stableId: "video:\(info.bvid):\(page.cid):sub:\(pageIdx)", title: pageTitle, artist: subtitle, coverUrl: itemCover, badgeText: "P\(pageIdx + 1)", isSubItem: hasExpandedExternalSubItems))
                entries.append(AudioModeDisplayQueueEntrySpec(playlistIndex: idx, pageIndex: pageIdx, bvid: info.bvid, cid: page.cid, isSubItem: hasExpandedExternalSubItems))
                if page.cid == info.cid || (resolvedCurrentIndex < 0 && idx == playlistIndex && pageIdx == 0) {
                    resolvedCurrentIndex = displayPosition
                }
            }
        } else {
            let identity = "\(item.bvid):\(item.cid)"
            let occurrence = occurrences[identity] ?? 0
            occurrences[identity] = occurrence + 1
            let displayPosition = items.count
            var matchedPageNumber: Int? = nil
            if item.bvid == info.bvid && info.pages.count > 1, let pageIdx = info.pages.firstIndex(where: { $0.cid == item.cid }) {
                matchedPageNumber = pageIdx + 1
            }
            let cover: String
            if item.bvid == info.bvid {
                cover = item.cover.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? info.pic : item.cover
            } else {
                cover = item.cover
            }
            let badge: String?
            if item.isLocalAudio {
                badge = localBadgeText
            } else if let pageNumber = matchedPageNumber {
                badge = "P\(pageNumber)"
            } else {
                badge = nil
            }
            items.append(AudioModeQueueItemSpec(stableId: "video:\(item.bvid):\(item.cid):\(occurrence)", title: item.title, artist: item.owner, coverUrl: cover, badgeText: badge, isSubItem: false))
            entries.append(AudioModeDisplayQueueEntrySpec(playlistIndex: idx, pageIndex: nil, bvid: item.bvid, cid: item.cid, isSubItem: false))
            if idx == playlistIndex { resolvedCurrentIndex = displayPosition }
        }
    }
    var safeCurrentIndex = 0
    if resolvedCurrentIndex >= 0 && resolvedCurrentIndex < items.count {
        safeCurrentIndex = resolvedCurrentIndex
    } else if playlistIndex >= 0 && playlistIndex < items.count {
        safeCurrentIndex = playlistIndex
    }
    return AudioModeDisplayQueueSpec(items: items, entries: entries, currentIndex: safeCurrentIndex, hasExpandedExternalSubItems: hasExpandedExternalSubItems)
}