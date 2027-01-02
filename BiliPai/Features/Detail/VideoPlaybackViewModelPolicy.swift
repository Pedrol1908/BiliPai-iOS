import Foundation

/// 上游 video/viewmodel/VideoPlaybackViewModel.kt 的 Swift 对照：播放 ViewModel 纯策略（当前播放列表索引回退、续播下一分 P 索引（跳过番剧剧集/循环）、上/下一个可用性三层判定、下一个推荐在竖屏会话/听视频/睡眠定时/单曲循环时的抑制门控）。
struct PlaylistEntryRefSpec: Equatable {
    let bvid: String
    let cid: Int64
}

struct PlaybackAvailabilitySpec: Equatable {
    let hasPage: Bool
    let hasSeasonEpisode: Bool
    let hasPlaylist: Bool
}

func resolveCurrentPlaylistIndexSpec(managerIndex: Int, items: [PlaylistEntryRefSpec], currentBvid: String?, currentCid: Int64) -> Int {
    if managerIndex >= 0 && managerIndex < items.count { return managerIndex }
    if let bvid = currentBvid {
        if currentCid > 0, let cidIndex = items.firstIndex(where: { $0.bvid == bvid && $0.cid == currentCid }) {
            return cidIndex
        }
        if let bvidIndex = items.firstIndex(where: { $0.bvid == bvid }) {
            return bvidIndex
        }
    }
    return 0
}

func resolveNextPlaylistIndexForContinuationSpec(items: [PlaylistEntryRefSpec], currentIndex: Int, seasonBvids: Set<String>, loopAtEnd: Bool, skipSeasonBvids: Bool) -> Int {
    if items.isEmpty || currentIndex < 0 || currentIndex >= items.count { return -1 }
    if !skipSeasonBvids {
        if currentIndex < items.count - 1 { return currentIndex + 1 }
        return loopAtEnd ? 0 : -1
    }
    if currentIndex + 1 <= items.count - 1 {
        for candidate in (currentIndex + 1)...(items.count - 1) {
            let bvid = items[candidate].bvid
            if !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !seasonBvids.contains(bvid) { return candidate }
        }
    }
    if loopAtEnd {
        for candidate in 0...currentIndex {
            let bvid = items[candidate].bvid
            if !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !seasonBvids.contains(bvid) { return candidate }
        }
    }
    return -1
}

func resolveCurrentNextAvailabilitySpec(hasNextPage: Bool, hasSeasonTarget: Bool, blocksSeason: Bool, hasNextInPlaylist: Bool) -> PlaybackAvailabilitySpec {
    let hasSeasonEpisode = !hasNextPage && !blocksSeason && hasSeasonTarget
    return PlaybackAvailabilitySpec(hasPage: hasNextPage, hasSeasonEpisode: hasSeasonEpisode, hasPlaylist: hasNextInPlaylist)
}

func resolveCurrentPreviousAvailabilitySpec(hasPreviousPage: Bool, hasSeasonTarget: Bool, blocksSeason: Bool, hasPreviousInPlaylist: Bool) -> PlaybackAvailabilitySpec {
    let hasSeasonEpisode = !hasPreviousPage && !blocksSeason && hasSeasonTarget
    return PlaybackAvailabilitySpec(hasPage: hasPreviousPage, hasSeasonEpisode: hasSeasonEpisode, hasPlaylist: hasPreviousInPlaylist)
}

func shouldAllowNextWatchSuggestionSpec(hasSuccessState: Bool, isPortraitPlaybackSessionActive: Bool, isAudioMode: Bool, suppressForSleepTimer: Bool, completionBehaviorIsRepeatOne: Bool) -> Bool {
    hasSuccessState && !isPortraitPlaybackSessionActive && !isAudioMode && !suppressForSleepTimer && !completionBehaviorIsRepeatOne
}