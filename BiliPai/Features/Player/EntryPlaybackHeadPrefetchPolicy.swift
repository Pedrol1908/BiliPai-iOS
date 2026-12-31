import Foundation

/// 上游 video/playback/policy/EntryPlaybackHeadPrefetch.kt 的 Swift 对照：进场起播许可等待期间为 HTTP/HTTPS 音视频轨规划头部字节预取目标。
let ENTRY_VIDEO_HEAD_PREFETCH_BYTES: Int64 = 512 * 1024
let ENTRY_AUDIO_HEAD_PREFETCH_BYTES: Int64 = 128 * 1024

struct EntryPlaybackHeadTarget: Equatable {
    let url: String
    let cacheKey: String
    let lengthBytes: Int64
}

private func shouldUsePlaybackMediaCache(_ url: String) -> Bool {
    url.hasPrefix("http://") || url.hasPrefix("https://")
}

private func buildEntryPlaybackCacheKey(rawUri: String, explicitKey: String?) -> String {
    if let explicitKey, !explicitKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return explicitKey }
    return rawUri
}

func resolveEntryPlaybackHeadPrefetchTargets(videoUrl: String, audioUrl: String?, cdnCacheKeysByUrl: [String: String], hasProvisionalPlayer: Bool, playbackStartAllowed: Bool, isDataSaverActive: Bool, isAudioOnlyMode: Bool) -> [EntryPlaybackHeadTarget] {
    if hasProvisionalPlayer || playbackStartAllowed || isDataSaverActive { return [] }
    var targets: [EntryPlaybackHeadTarget] = []
    let trimmedVideo = videoUrl.trimmingCharacters(in: .whitespacesAndNewlines)
    if !isAudioOnlyMode && !trimmedVideo.isEmpty && shouldUsePlaybackMediaCache(trimmedVideo) {
        let explicitKey = cdnCacheKeysByUrl[trimmedVideo]?.trimmingCharacters(in: .whitespacesAndNewlines)
        let cacheKey = buildEntryPlaybackCacheKey(rawUri: trimmedVideo, explicitKey: (explicitKey?.isEmpty ?? true) ? nil : explicitKey)
        targets.append(EntryPlaybackHeadTarget(url: trimmedVideo, cacheKey: cacheKey, lengthBytes: ENTRY_VIDEO_HEAD_PREFETCH_BYTES))
    }
    let trimmedAudio = audioUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if !trimmedAudio.isEmpty && shouldUsePlaybackMediaCache(trimmedAudio) {
        let explicitKey = cdnCacheKeysByUrl[trimmedAudio]?.trimmingCharacters(in: .whitespacesAndNewlines)
        let cacheKey = buildEntryPlaybackCacheKey(rawUri: trimmedAudio, explicitKey: (explicitKey?.isEmpty ?? true) ? nil : explicitKey)
        targets.append(EntryPlaybackHeadTarget(url: trimmedAudio, cacheKey: cacheKey, lengthBytes: ENTRY_AUDIO_HEAD_PREFETCH_BYTES))
    }
    return targets
}