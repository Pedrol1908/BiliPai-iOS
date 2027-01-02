import Foundation

/// 上游 audio/screen/ListenVideoScreen.kt 的 Swift 对照：听视频页（路由承载列表/历史/睡眠定时/分区自定义/黑名单/本地管理五个弹层状态；NowPlaying 含 bvid/标题/作者/封面；外部播放列表条目映射为 ListenVideoTrack（时长秒转毫秒、艺术家名取 owner、头像取 ownerFace）并按起始索引回传首个 bvid；黑名单以 bvid 过滤；分区偏好由隐藏分区原始串与默认分区原始串经 reconcile 归一为默认分区加可见分区列表；分区偏好加载完成后同步给 ViewModel；返回手势与分页切换）。
struct ListenVideoScreenSpecNowPlaying: Equatable {
    let bvid: String
    let title: String
    let artist: String
    let coverUrl: String
}

struct ListenVideoScreenSpecTrack: Equatable {
    let bvid: String
    let cid: Int64
    let title: String
    let coverUrl: String
    let durationMs: Int64
    let artistId: Int64
    let artistName: String
    let artistAvatarUrl: String
}

struct ListenVideoScreenSpecPlaylistItem: Equatable {
    let bvid: String
    let cid: Int64
    let title: String
    let cover: String
    let durationSeconds: Int
    let owner: String
    let ownerFace: String
}

struct ListenVideoScreenSpecSectionPreferences: Equatable {
    let defaultSection: String
    let visibleSections: [String]
}

let LISTEN_VIDEO_SCREEN_SPEC_SECTION_KEYS: [String] = ["PLAY_HISTORY", "FAVORITES", "PLAYLISTS", "LATER", "RECOMMEND"]

func mapListenVideoScreenSpecPlaylistToTracks(items: [ListenVideoScreenSpecPlaylistItem]) -> [ListenVideoScreenSpecTrack] {
    items.map { item in
        ListenVideoScreenSpecTrack(bvid: item.bvid, cid: item.cid, title: item.title, coverUrl: item.cover, durationMs: Int64(max(0, item.durationSeconds)) * 1_000, artistId: 0, artistName: item.owner, artistAvatarUrl: item.ownerFace)
    }
}

func resolveListenVideoScreenSpecStartTrack(items: [ListenVideoScreenSpecPlaylistItem], startIndex: Int) -> ListenVideoScreenSpecTrack? {
    let tracks = mapListenVideoScreenSpecPlaylistToTracks(items: items)
    guard startIndex >= 0, startIndex < tracks.count else { return nil }
    return tracks[startIndex]
}

func reconcileListenVideoScreenSpecSectionPreferences(hiddenSectionsRaw: String?, defaultSectionRaw: String?) -> ListenVideoScreenSpecSectionPreferences {
    let normalizedHidden = Set((hiddenSectionsRaw ?? "").split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty })
    let visible = LISTEN_VIDEO_SCREEN_SPEC_SECTION_KEYS.filter { !normalizedHidden.contains($0) }
    let requestedDefault = (defaultSectionRaw ?? "").trimmingCharacters(in: .whitespaces)
    let resolvedDefault = visible.contains(requestedDefault) ? requestedDefault : (visible.first ?? LISTEN_VIDEO_SCREEN_SPEC_SECTION_KEYS[0])
    return ListenVideoScreenSpecSectionPreferences(defaultSection: resolvedDefault, visibleSections: visible)
}

func filterListenVideoScreenSpecBlockedBvids(_ bvids: [String], blocked: Set<String>) -> [String] {
    bvids.filter { !blocked.contains($0) }
}

func shouldShowListenVideoScreenSpecSleepTimerEntry(currentTrackExists: Bool) -> Bool {
    currentTrackExists
}

func resolveListenVideoScreenSpecNowPlayingSubtitle(artist: String, fallback: String) -> String {
    let trimmed = artist.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? fallback : trimmed
}