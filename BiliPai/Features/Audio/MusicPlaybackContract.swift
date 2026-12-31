import Foundation

/// 上游 MusicPlaybackContract.kt 的 Swift 对照：音乐播放来源/归属、队列控制状态与播放器 UI 状态模型。
enum MusicPlaybackSource: Equatable {
    case audioSong(sid: Int64)
    case videoAudio(bvid: String, cid: Int64, title: String)
    var stableId: String {
        switch self {
        case .audioSong(let sid): return "au:" + String(sid)
        case .videoAudio(let bvid, let cid, _): return "video:" + bvid + ":" + String(cid)
        }
    }
}

enum MusicPlaybackOwner: Equatable {
    case miniPlayerManager, playerViewModel
}

struct MusicQueueControlState: Equatable {
    let hasPrevious: Bool
    let hasNext: Bool
    let showQueue: Bool
}

struct MusicQueueItemUi: Equatable {
    var stableId: String = ""
    var title: String = ""
    var artist: String = ""
    var coverUrl: String = ""
    var isSubItem: Bool = false
    var badgeText: String? = nil
}

struct MusicLyricCandidateUi: Equatable {
    var title: String = ""
    var artist: String = ""
    var sourceLabel: String = ""
}

struct MusicPlayerUiState: Equatable {
    var title: String = "未知歌曲"
    var artist: String = ""
    var description: String = ""
    var authorAvatarUrl: String = ""
    var ownerMid: Int64 = 0
    var coverUrl: String = ""
    var isLoading: Bool = false
    var error: String? = nil
    var isPlaying: Bool = false
    var isBuffering: Bool = false
    var positionMs: Int64 = 0
    var durationMs: Int64 = 0
    var lyrics: BiliLyricDocument? = nil
    var lyricsError: String? = nil
    var lyricCandidates: [MusicLyricCandidateUi] = []
    var isLyricsSearching: Bool = false
    var queue: [MusicQueueItemUi] = []
    var currentQueueIndex: Int = -1
    var playMode: MusicPlayMode = .sequential
    var shuffleEnabled: Bool = false
    var playbackSpeed: Float = 1
    var likeCount: Int = 0
    var commentCount: Int = 0
    var favoriteCount: Int = 0
    var shareCount: Int = 0
    var queueControls: MusicQueueControlState {
        MusicPlaybackContract.resolveMusicQueueControlState(queueSize: queue.count, currentIndex: currentQueueIndex, playMode: playMode, shuffleEnabled: shuffleEnabled)
    }
}

enum MusicPlaybackContract {
    static func resolveMusicPlaybackOwner(source: MusicPlaybackSource) -> MusicPlaybackOwner {
        switch source { case .audioSong: return .miniPlayerManager; case .videoAudio: return .playerViewModel }
    }

    static func resolveMusicQueueControlState(queueSize: Int, currentIndex: Int, playMode: MusicPlayMode = .sequential, shuffleEnabled: Bool = false) -> MusicQueueControlState {
        if queueSize <= 0 || currentIndex < 0 || currentIndex >= queueSize { return MusicQueueControlState(hasPrevious: false, hasNext: false, showQueue: false) }
        let wrapsQueue = shuffleEnabled || playMode != .sequential
        return MusicQueueControlState(hasPrevious: queueSize > 1 && (wrapsQueue || currentIndex > 0), hasNext: queueSize > 1 && (wrapsQueue || currentIndex < queueSize - 1), showQueue: true)
    }

    static func shouldReleaseMusicPlayerOnScreenExit(isManagedByMiniPlayer: Bool) -> Bool {
        !isManagedByMiniPlayer
    }
}