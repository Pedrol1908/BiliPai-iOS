import Foundation

/// 上游 video/player/PlaylistManager.kt 的 Swift 对照：播放列表管理（playlist_manager_state/snapshot_json 持久化、SHUFFLE 恢复为 REPEAT_ALL+随机、线性上下曲、循环判定与随机历史/已播集合推进）。
let PLAYLIST_MANAGER_PREFS_NAME = "playlist_manager_state"
let PLAYLIST_MANAGER_SNAPSHOT_KEY = "snapshot_json"

func mediaPlayModeShouldWrap(_ playMode: String) -> Bool { playMode == "REPEAT_ALL" || playMode == "SHUFFLE" }

func resolveRestoredPlayTransportSpec(storedPlayMode: String, storedShuffleEnabled: Bool) -> (playMode: String, shuffleEnabled: Bool) {
    let shuffle = storedShuffleEnabled || storedPlayMode == "SHUFFLE"
    let mode = storedPlayMode == "SHUFFLE" ? "REPEAT_ALL" : storedPlayMode
    return (mode, shuffle)
}

func resolveLinearPlayNextIndexSpec(playlistSize: Int, currentIndex: Int, wrap: Bool) -> Int? {
    if playlistSize <= 0 || currentIndex < 0 || currentIndex >= playlistSize { return nil }
    if currentIndex < playlistSize - 1 { return currentIndex + 1 }
    return wrap ? 0 : nil
}

func resolveLinearPlayPreviousIndexSpec(playlistSize: Int, currentIndex: Int, wrap: Bool) -> Int? {
    if playlistSize <= 0 || currentIndex < 0 || currentIndex >= playlistSize { return nil }
    if currentIndex > 0 { return currentIndex - 1 }
    return wrap ? playlistSize - 1 : nil
}

struct ShuffleProgressSpec: Equatable {
    var history: [Int] = []
    var historyIndex: Int = -1
    var cyclePlayed: Set<Int> = []
}

struct ShuffleAdvanceResultSpec: Equatable { var nextIndex: Int?; var progress: ShuffleProgressSpec }

func advanceShuffleProgressSpec(playlistSize: Int, currentIndex: Int, progress: ShuffleProgressSpec, chooseCandidate: ([Int]) -> Int) -> ShuffleAdvanceResultSpec {
    if playlistSize <= 0 || currentIndex < 0 || currentIndex >= playlistSize {
        return ShuffleAdvanceResultSpec(nextIndex: nil, progress: ShuffleProgressSpec())
    }
    let validHistory = progress.history.filter { $0 >= 0 && $0 < playlistSize }
    let traversed: [Int]
    if validHistory.isEmpty || progress.historyIndex < 0 {
        traversed = [currentIndex]
    } else {
        traversed = Array(validHistory.prefix(min(progress.historyIndex + 1, validHistory.count)))
    }
    var baseHistory = traversed.last == currentIndex ? traversed : traversed + [currentIndex]
    let baseHistoryIndex = baseHistory.count - 1
    var baseCyclePlayed = Set(progress.cyclePlayed.filter { $0 >= 0 && $0 < playlistSize })
    baseCyclePlayed.insert(currentIndex)
    if baseHistoryIndex < validHistory.count - 1 {
        let next = validHistory[baseHistoryIndex + 1]
        return ShuffleAdvanceResultSpec(nextIndex: next, progress: ShuffleProgressSpec(history: validHistory, historyIndex: baseHistoryIndex + 1, cyclePlayed: baseCyclePlayed.union([next])))
    }
    let candidatesExcludingCurrent = (0..<playlistSize).filter { $0 != currentIndex }
    if candidatesExcludingCurrent.isEmpty {
        return ShuffleAdvanceResultSpec(nextIndex: nil, progress: ShuffleProgressSpec(history: baseHistory, historyIndex: baseHistoryIndex, cyclePlayed: [currentIndex]))
    }
    var cyclePlayed = baseCyclePlayed
    var candidates = candidatesExcludingCurrent.filter { !cyclePlayed.contains($0) }
    if candidates.isEmpty {
        cyclePlayed = [currentIndex]
        candidates = candidatesExcludingCurrent
    }
    let next = chooseCandidate(candidates)
    baseHistory.append(next)
    cyclePlayed.insert(next)
    return ShuffleAdvanceResultSpec(nextIndex: next, progress: ShuffleProgressSpec(history: baseHistory, historyIndex: baseHistory.count - 1, cyclePlayed: cyclePlayed))
}