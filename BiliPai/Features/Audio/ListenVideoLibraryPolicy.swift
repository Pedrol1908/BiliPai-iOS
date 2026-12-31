import Foundation

/// 上游 ListenVideoLibraryPolicy.kt 的 Swift 对照：听视频歌单/专辑/歌手映射、播放选择、搜索过滤与分区偏好持久化。
enum ListenVideoSection: String, CaseIterable, Equatable {
    case playlists, albums, artists, local
    var displayTitle: String {
        switch self { case .playlists: return "歌单"; case .albums: return "专辑"; case .artists: return "歌手"; case .local: return "本地" }
    }
}

struct ListenVideoUpper: Equatable {
    var mid: Int64 = 0
    var name: String = ""
    var face: String = ""
}

struct ListenVideoUgc: Equatable {
    var firstCid: Int64 = 0
}

struct ListenVideoFolder: Equatable {
    var id: Int64 = 0
    var title: String = ""
    var cover: String = ""
    var media_count: Int = 0
    var source: FavFolderSource = .other
    var type: Int = 0
    var mid: Int64 = 0
    var upperMid: Int64 = 0
    var upperName: String = ""
}

struct ListenVideoResource: Equatable {
    var id: Int64 = 0
    var type: Int = 0
    var title: String = ""
    var cover: String = ""
    var bvid: String = ""
    var bv_id: String = ""
    var media_count: Int = 0
    var season_id: Int64 = 0
    var upper: ListenVideoUpper? = nil
    var ugc: ListenVideoUgc? = nil
    var duration: Int = 0
}

struct ListenVideoPlaylist: Equatable {
    var mediaId: Int64 = 0
    var title: String = ""
    var coverUrl: String = ""
    var trackCount: Int = 0
    var source: FavFolderSource = .other
}

struct ListenVideoAlbum: Equatable {
    var seasonId: Int64 = 0
    var ownerMid: Int64 = 0
    var title: String = ""
    var coverUrl: String = ""
    var trackCount: Int = 0
    var artistName: String = ""
}

struct ListenVideoTrack: Equatable {
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var coverUrl: String = ""
    var durationMs: Int64 = 0
    var artistId: Int64 = 0
    var artistName: String = ""
    var artistAvatarUrl: String = ""
}

struct ListenVideoArtist: Equatable {
    var mid: Int64 = 0
    var name: String = ""
    var avatarUrl: String = ""
    var tracks: [ListenVideoTrack] = []
}

struct ListenVideoPlaylistItem: Equatable {
    var bvid: String = ""
    var cid: Int64 = 0
    var title: String = ""
    var cover: String = ""
    var owner: String = ""
    var ownerFace: String = ""
    var duration: Int64 = 0
}

struct ListenVideoPlaybackSelection: Equatable {
    let items: [ListenVideoPlaylistItem]
    let startIndex: Int
}

struct ListenVideoSectionPreferences: Equatable {
    let hiddenSections: Set<ListenVideoSection>
    let visibleSections: [ListenVideoSection]
    let defaultSection: ListenVideoSection
}

enum ListenVideoLibraryPolicy {
    static func mapListenVideoPlaylists(folders: [ListenVideoFolder]) -> [ListenVideoPlaylist] {
        var seen = Set<Int64>()
        return folders.compactMap { folder -> ListenVideoPlaylist? in
            if folder.source != .owned || folder.id <= 0 || folder.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
            if !seen.insert(folder.id).inserted { return nil }
            return ListenVideoPlaylist(mediaId: folder.id, title: folder.title.trimmingCharacters(in: .whitespacesAndNewlines), coverUrl: folder.cover.trimmingCharacters(in: .whitespacesAndNewlines), trackCount: max(folder.media_count, 0), source: folder.source)
        }
    }

    static func mapListenVideoAlbums(collectedFolders: [ListenVideoFolder], resources: [ListenVideoResource]) -> [ListenVideoAlbum] {
        var merged: [Int64: ListenVideoAlbum] = [:]
        var order: [Int64] = []
        func upsert(_ candidate: ListenVideoAlbum) {
            if let existing = merged[candidate.seasonId] {
                var updated = existing
                if updated.ownerMid <= 0 { updated.ownerMid = candidate.ownerMid }
                if updated.coverUrl.isEmpty { updated.coverUrl = candidate.coverUrl }
                updated.trackCount = max(updated.trackCount, candidate.trackCount)
                if updated.artistName.isEmpty { updated.artistName = candidate.artistName }
                merged[candidate.seasonId] = updated
            } else {
                order.append(candidate.seasonId)
                merged[candidate.seasonId] = candidate
            }
        }
        for folder in collectedFolders {
            if folder.type != 21 || folder.id <= 0 || folder.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
            let ownerMid = folder.upperMid > 0 ? folder.upperMid : max(folder.mid, 0)
            upsert(ListenVideoAlbum(seasonId: folder.id, ownerMid: ownerMid, title: folder.title.trimmingCharacters(in: .whitespacesAndNewlines), coverUrl: folder.cover.trimmingCharacters(in: .whitespacesAndNewlines), trackCount: max(folder.media_count, 0), artistName: folder.upperName.trimmingCharacters(in: .whitespacesAndNewlines)))
        }
        for resource in resources {
            if resource.type != 21 || resource.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { continue }
            let seasonId = resource.season_id > 0 ? resource.season_id : (resource.id > 0 ? resource.id : 0)
            if seasonId <= 0 { continue }
            upsert(ListenVideoAlbum(seasonId: seasonId, ownerMid: max(resource.upper?.mid ?? 0, 0), title: resource.title.trimmingCharacters(in: .whitespacesAndNewlines), coverUrl: resource.cover.trimmingCharacters(in: .whitespacesAndNewlines), trackCount: max(resource.media_count, 0), artistName: (resource.upper?.name ?? "").trimmingCharacters(in: .whitespacesAndNewlines)))
        }
        return order.compactMap { merged[$0] }
    }

    static func toListenVideoTrackOrNull(_ resource: ListenVideoResource) -> ListenVideoTrack? {
        if resource.type == 21 { return nil }
        let resolvedBvid = (resource.bvid.isEmpty ? resource.bv_id : resource.bvid).trimmingCharacters(in: .whitespacesAndNewlines)
        guard let artist = resource.upper, !resolvedBvid.isEmpty, artist.mid > 0 else { return nil }
        let title = resource.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? resolvedBvid : resource.title.trimmingCharacters(in: .whitespacesAndNewlines)
        var artistName = artist.name.trimmingCharacters(in: .whitespacesAndNewlines)
        if artistName.isEmpty { artistName = "UP主" + String(artist.mid) }
        return ListenVideoTrack(bvid: resolvedBvid, cid: resource.ugc?.firstCid ?? 0, title: title, coverUrl: resource.cover.trimmingCharacters(in: .whitespacesAndNewlines), durationMs: Int64(max(resource.duration, 0)) * 1000, artistId: artist.mid, artistName: artistName, artistAvatarUrl: artist.face.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    static func filterBlacklistedListenTracks(tracks: [ListenVideoTrack], blockedBvids: Set<String>) -> [ListenVideoTrack] {
        if blockedBvids.isEmpty || tracks.isEmpty { return tracks }
        return tracks.filter { track in
            let bvid = track.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
            return bvid.isEmpty || !blockedBvids.contains(bvid)
        }
    }

    static func mapListenVideoArtists(resources: [ListenVideoResource], blockedBvids: Set<String> = []) -> [ListenVideoArtist] {
        var seen = Set<String>()
        let tracks = resources.compactMap(toListenVideoTrackOrNull).filter { seen.insert($0.bvid).inserted }
        let filtered = filterBlacklistedListenTracks(tracks: tracks, blockedBvids: blockedBvids)
        var groups: [Int64: [ListenVideoTrack]] = [:]
        var order: [Int64] = []
        for track in filtered {
            if groups[track.artistId] == nil { order.append(track.artistId) }
            groups[track.artistId, default: []].append(track)
        }
        return order.compactMap { mid -> ListenVideoArtist? in
            guard let artistTracks = groups[mid], let first = artistTracks.first else { return nil }
            return ListenVideoArtist(mid: mid, name: first.artistName, avatarUrl: first.artistAvatarUrl, tracks: artistTracks)
        }.sorted { $0.name.lowercased() < $1.name.lowercased() }
    }

    static func resolveListenVideoPlaybackSelection(tracks: [ListenVideoTrack], clickedBvid: String) -> ListenVideoPlaybackSelection {
        var seen = Set<String>()
        let playableTracks = tracks.filter { !$0.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.filter { seen.insert($0.bvid).inserted }
        let items = playableTracks.map { track in
            ListenVideoPlaylistItem(bvid: track.bvid, cid: track.cid, title: track.title, cover: track.coverUrl, owner: track.artistName, ownerFace: track.artistAvatarUrl, duration: track.durationMs / 1000)
        }
        let clickedIndex = playableTracks.firstIndex(where: { $0.bvid == clickedBvid }) ?? -1
        let startIndex: Int
        if items.isEmpty { startIndex = -1 } else if clickedIndex >= 0 { startIndex = clickedIndex } else { startIndex = 0 }
        return ListenVideoPlaybackSelection(items: items, startIndex: startIndex)
    }

    static func filterListenVideoPlaylists(_ playlists: [ListenVideoPlaylist], query: String) -> [ListenVideoPlaylist] {
        let normalized = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.isEmpty { return playlists }
        return playlists.filter { $0.title.localizedCaseInsensitiveContains(normalized) }
    }

    static func filterListenVideoAlbums(_ albums: [ListenVideoAlbum], query: String) -> [ListenVideoAlbum] {
        let normalized = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.isEmpty { return albums }
        return albums.filter { $0.title.localizedCaseInsensitiveContains(normalized) || $0.artistName.localizedCaseInsensitiveContains(normalized) }
    }

    static func filterListenVideoArtists(_ artists: [ListenVideoArtist], query: String) -> [ListenVideoArtist] {
        let normalized = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if normalized.isEmpty { return artists }
        return artists.filter { $0.name.localizedCaseInsensitiveContains(normalized) || $0.tracks.contains(where: { $0.title.localizedCaseInsensitiveContains(normalized) }) }
    }

    static func parseHiddenListenVideoSections(_ raw: String?) -> Set<ListenVideoSection> {
        guard let raw = raw, !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return [] }
        var result = Set<ListenVideoSection>()
        for token in raw.split(separator: ",") {
            let normalized = token.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
            if let section = ListenVideoSection.allCases.first(where: { $0.rawValue.uppercased() == normalized }) { result.insert(section) }
        }
        return result
    }

    static func serializeHiddenListenVideoSections(_ hidden: Set<ListenVideoSection>) -> String {
        ListenVideoSection.allCases.filter { hidden.contains($0) }.map { $0.rawValue.uppercased() }.joined(separator: ",")
    }

    static func resolveVisibleListenVideoSections(_ hidden: Set<ListenVideoSection>) -> [ListenVideoSection] {
        let visible = ListenVideoSection.allCases.filter { !hidden.contains($0) }
        return visible.isEmpty ? ListenVideoSection.allCases : visible
    }

    static func resolveDefaultListenVideoSection(rawDefault: String?, visibleSections: [ListenVideoSection]) -> ListenVideoSection {
        let safeVisible = visibleSections.isEmpty ? ListenVideoSection.allCases : visibleSections
        let normalized = (rawDefault ?? "").trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if let requested = ListenVideoSection.allCases.first(where: { $0.rawValue.uppercased() == normalized }), safeVisible.contains(requested) { return requested }
        return safeVisible[0]
    }

    static func reconcileListenVideoSectionPreferences(rawHidden: String?, rawDefault: String?) -> ListenVideoSectionPreferences {
        let parsedHidden = parseHiddenListenVideoSections(rawHidden)
        let visible = resolveVisibleListenVideoSections(parsedHidden)
        let effectiveHidden = visible.count == ListenVideoSection.allCases.count ? [] : parsedHidden
        let effectiveDefault = resolveDefaultListenVideoSection(rawDefault: rawDefault, visibleSections: visible)
        return ListenVideoSectionPreferences(hiddenSections: effectiveHidden, visibleSections: visible, defaultSection: effectiveDefault)
    }

    static func toggleListenVideoSectionVisibility(currentHidden: Set<ListenVideoSection>, section: ListenVideoSection, visible: Bool) -> Set<ListenVideoSection>? {
        let nextHidden = visible ? currentHidden.subtracting([section]) : currentHidden.union([section])
        if ListenVideoSection.allCases.allSatisfy({ nextHidden.contains($0) }) { return nil }
        return nextHidden
    }

    static func formatListenVideoVisibleSectionsSummary(visibleSections: [ListenVideoSection]) -> String {
        if visibleSections.count == ListenVideoSection.allCases.count { return "全部显示" }
        return visibleSections.map { $0.displayTitle }.joined(separator: "、")
    }
}