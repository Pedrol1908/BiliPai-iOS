import Foundation

/// 上游 video/viewmodel/VideoPlaybackPolicies.kt 的 Swift 对照：播放策略（2.5s 首帧回退/10s 卡顿恢复/5s 起播恢复、看完阈值 5s 与 -2 哨兵、CDN 故障切换候选轮转、空降撤销/跳过保持播放、听视频合集与分 P 队列）。
let PLAYBACK_CDN_FIRST_FRAME_FALLBACK_TIMEOUT_MS: Int64 = 2_500
let PLAYBACK_STALL_RECOVERY_TIMEOUT_MS: Int64 = 10_000
let PLAYBACK_STARTUP_RECOVERY_TIMEOUT_MS: Int64 = 5_000
let HISTORY_FINISH_THRESHOLD_MS: Int64 = 5_000
let HISTORY_PROGRESS_FINISHED: Int64 = -2
let PUBLIC_VIDEO_NOTE_PAGE_SIZE = 10

struct PlaybackStallRecoveryDecisionSpec: Equatable {
    var nextCdnIndex: Int?
    var shouldSwitchCdn: Bool { nextCdnIndex != nil }
}

func resolvePlaybackStallRecoveryDecisionSpec(playbackState: Int, playWhenReady: Bool, firstFrameRendered: Bool, forwardBufferDurationMs: Int64, currentCdnIndex: Int, cdnCandidateCount: Int, attemptedCdnIndexes: Set<Int>, usesAdaptivePlayback: Bool) -> PlaybackStallRecoveryDecisionSpec {
    let bufferGate: Int64 = firstFrameRendered ? 0 : 500
    if playbackState != 2 || !playWhenReady || forwardBufferDurationMs > bufferGate || cdnCandidateCount <= 1 || usesAdaptivePlayback {
        return PlaybackStallRecoveryDecisionSpec(nextCdnIndex: nil)
    }
    for offset in 1..<cdnCandidateCount {
        let candidate = (currentCdnIndex + offset) % cdnCandidateCount
        if !attemptedCdnIndexes.contains(candidate) { return PlaybackStallRecoveryDecisionSpec(nextCdnIndex: candidate) }
    }
    return PlaybackStallRecoveryDecisionSpec(nextCdnIndex: nil)
}

struct SponsorUndoSkipUiStateSpec: Equatable {
    var segmentId: String
    var categoryName: String
    var startMs: Int64
    var endMs: Int64
    var savedSeconds: Int
}

func buildSponsorUndoSkipUiStateSpec(segmentId: String?, categoryName: String?, startMs: Int64?, endMs: Int64?) -> SponsorUndoSkipUiStateSpec? {
    guard let id = segmentId?.trimmingCharacters(in: .whitespacesAndNewlines), !id.isEmpty, let start = startMs, let end = endMs else { return nil }
    let safeStart = max(start, 0)
    if end <= safeStart { return nil }
    let name = (categoryName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "")
    return SponsorUndoSkipUiStateSpec(segmentId: id, categoryName: name.isEmpty ? "广告/恰饭" : name, startMs: safeStart, endMs: end, savedSeconds: max(Int((end - safeStart) / 1000), 1))
}

func shouldResumePlaybackAfterSponsorBlockSkipSpec(playWhenReadyBeforeSkip: Bool) -> Bool { true }

func resolveSponsorBlockSkipTargetPositionMsSpec(requestedPositionMs: Int64, durationMs: Int64) -> Int64 {
    let requested = max(requestedPositionMs, 0)
    if durationMs <= 0 { return requested }
    return min(requested, durationMs)
}

func resolveUgcSeasonEpisodeIndexSpec(episodeBvids: [String], episodeCids: [Int64], currentBvid: String, currentCid: Int64) -> Int {
    if currentBvid.isEmpty { return -1 }
    if currentCid > 0 {
        if let exact = (0..<episodeBvids.count).first(where: { episodeBvids[$0] == currentBvid && episodeCids[$0] == currentCid }) { return exact }
    }
    return episodeBvids.firstIndex(of: currentBvid) ?? -1
}

func shouldApplyAudioModeCollectionPlaylistSpec(isInAudioMode: Bool, keepExternalPlaylist: Bool) -> Bool {
    isInAudioMode && !keepExternalPlaylist
}

func shouldYieldSpaceQueueToAudioModeCollectionSpec(isInAudioMode: Bool, externalPlaylistSource: String, pageCount: Int, playableSeasonCount: Int) -> Bool {
    if !isInAudioMode || externalPlaylistSource != "SPACE" { return false }
    return pageCount > 1 || playableSeasonCount > 1
}

func resolveAudioModePagePlaylistStartIndexSpec(pageCids: [Int64], currentCid: Int64) -> Int {
    pageCids.firstIndex(of: currentCid) ?? 0
}