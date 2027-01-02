import Foundation

/// 上游 video/usecase/VideoPlaybackUseCase.kt 的 Swift 对照：播放用例（时长回退分 P 秒×1000、看完位置缓存归零、BV 且 cid>0 并行引导、av/空白补拉相关推荐、自适应 DASH 四条件、seek 后恢复与缓冲暂停）。
func resolveVideoLoadDurationMsSpec(playUrlDurationMs: Int64, pageDurationSeconds: Int64?) -> Int64 {
    let safe = max(playUrlDurationMs, 0)
    if safe > 0 { return safe }
    return max(pageDurationSeconds ?? 0, 0) * 1000
}

func resolveRestoredPlaybackPositionMsSpec(cachedPositionMs: Int64, videoDurationMs: Int64, completionPositionMs: Int64) -> Int64 {
    if cachedPositionMs <= 0 { return 0 }
    if videoDurationMs > 0 && cachedPositionMs >= completionPositionMs { return 0 }
    return cachedPositionMs
}

func resolvePlaybackBootstrapModeSpec(bvid: String, cid: Int64) -> String {
    let trimmed = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.hasPrefix("BV") || trimmed.hasPrefix("bv") { if cid > 0 { return "DETAIL_AND_PLAYURL_PARALLEL" } }
    return "DETAIL_ONLY"
}

func resolvePlaybackBootstrapCidSpec(requestCid: Int64, cachedCid: Int64) -> Int64 {
    requestCid > 0 ? requestCid : max(cachedCid, 0)
}

func shouldFetchRelatedVideosAfterVideoDetailSpec(bvid: String) -> Bool {
    let normalized = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    return normalized.isEmpty || normalized.lowercased().hasPrefix("av")
}

func resolveRelatedVideosRequestBvidSpec(requestBvid: String, canonicalBvid: String) -> String {
    let request = requestBvid.trimmingCharacters(in: .whitespacesAndNewlines)
    if request.lowercased().hasPrefix("bv") { return request }
    let canonical = canonicalBvid.trimmingCharacters(in: .whitespacesAndNewlines)
    return canonical.lowercased().hasPrefix("bv") ? canonical : ""
}

func shouldUseAdaptiveDashPlaybackSpec(dashSegmentRequestsEnabled: Bool, videoTrackCount: Int, audioUrl: String?, audioTrackCount: Int, allTracksHaveByteRanges: Bool) -> Bool {
    if !dashSegmentRequestsEnabled { return false }
    if videoTrackCount == 0 { return false }
    let audio = audioUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if !audio.isEmpty && audioTrackCount == 0 { return false }
    return allTracksHaveByteRanges
}

func resolveDashSegmentByteRangeCompleteSpec(initialization: String?, indexRange: String?) -> Bool {
    !(initialization ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !(indexRange ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func shouldResumePlaybackAfterUserSeekSpec(playWhenReadyBeforeSeek: Bool, playbackStateBeforeSeek: Int) -> Bool {
    playWhenReadyBeforeSeek || playbackStateBeforeSeek == 4
}

func shouldPauseForPlaybackToggleSpec(isPlaying: Bool, playWhenReady: Bool, playbackState: Int) -> Bool {
    playWhenReady && (isPlaying || playbackState == 2)
}