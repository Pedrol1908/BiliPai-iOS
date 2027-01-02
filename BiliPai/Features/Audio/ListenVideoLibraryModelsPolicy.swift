import Foundation

/// 上游 audio/library/ListenVideoLibraryModels.kt 的 Swift 对照：听视频库模型（曲目/歌单/专辑/UP 主/播放选择/4 个分区枚举与隐藏/可见/默认分区偏好默认值）。
struct ListenVideoTrackSpec: Equatable {
    let bvid: String
    let cid: Int64
    let title: String
    let coverUrl: String
    let durationMs: Int64
    let artistId: Int64
    let artistName: String
    let artistAvatarUrl: String
}

struct ListenVideoPlaylistSpec: Equatable {
    let mediaId: Int64
    let title: String
    let coverUrl: String
    let trackCount: Int
    let source: String
}

struct ListenVideoAlbumSpec: Equatable {
    let seasonId: Int64
    let ownerMid: Int64
    let title: String
    let coverUrl: String
    let trackCount: Int
    let artistName: String
}

struct ListenVideoArtistSpec: Equatable {
    let mid: Int64
    let name: String
    let avatarUrl: String
    let tracks: [ListenVideoTrackSpec]
}

struct ListenVideoPlaybackSelectionSpec: Equatable {
    let items: [String]
    let startIndex: Int
}

enum ListenVideoLibrarySectionSpec: String, Equatable, CaseIterable {
    case playlists = "PLAYLISTS"
    case albums = "ALBUMS"
    case artists = "ARTISTS"
    case local = "LOCAL"
}

struct ListenVideoSectionPreferencesSpec: Equatable {
    var hiddenSections: Set<ListenVideoLibrarySectionSpec> = []
    var visibleSections: [ListenVideoLibrarySectionSpec] = ListenVideoLibrarySectionSpec.allCases
    var defaultSection: ListenVideoLibrarySectionSpec = .playlists
}