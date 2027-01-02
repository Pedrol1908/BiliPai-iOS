import Foundation

/// 上游 audio/viewmodel/MusicViewModel.kt 的 Swift 对照：音乐播放状态（当前曲目/队列/播放态、歌词加载结果与候选、错误、循环/随机与进度）。
struct MusicUiStateSpec: Equatable {
    var currentSongId: String?
    var queueIds: [String]
    var isPlaying: Bool
    var isLoading: Bool
    var lyricsLoaded: Bool
    var lyricCandidateCount: Int
    var errorMessage: String?
    var repeatMode: String = "OFF"
    var shuffleEnabled: Bool = false
}

func resolveMusicUiStateSpec(currentSongId: String?, queueIds: [String], isPlaying: Bool, isLoading: Bool, lyricsLoaded: Bool, lyricCandidateCount: Int, errorMessage: String?) -> MusicUiStateSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return MusicUiStateSpec(currentSongId: currentSongId, queueIds: queueIds, isPlaying: isPlaying && currentSongId != nil, isLoading: isLoading, lyricsLoaded: lyricsLoaded, lyricCandidateCount: max(lyricCandidateCount, 0), errorMessage: trimmed.isEmpty ? nil : trimmed)
}

func resolveMusicNextRepeatMode(_ current: String) -> String {
    switch current {
    case "OFF": return "ALL"
    case "ALL": return "ONE"
    default: return "OFF"
    }
}

func resolveMusicNextSongId(queueIds: [String], currentSongId: String?, shuffle: Bool, seed: UInt64) -> String? {
    guard !queueIds.isEmpty else { return nil }
    if shuffle { return queueIds[Int(seed % UInt64(queueIds.count))] }
    guard let current = currentSongId, let index = queueIds.firstIndex(of: current) else { return queueIds.first }
    return queueIds[(index + 1) % queueIds.count]
}