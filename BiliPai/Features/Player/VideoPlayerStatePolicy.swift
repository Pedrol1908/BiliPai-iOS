import Foundation

/// 上游 video/state/VideoPlayerState.kt 的 Swift 对照：播放器状态与缓冲策略（通知 id 1001、通道 media_playback_channel、主题色 0xFFFB7299；音频专用目标缓冲 4MB、低内存 16MB、常规 28MB、弹性 40MB；PlayerBufferPolicy 字段 minBufferMs/maxBufferMs/bufferForPlaybackMs/bufferForPlaybackAfterRebufferMs/earlyPlaybackMaxBufferMs/targetBufferBytes/backBufferMs 默认 15000；按 Wi-Fi/弹性/低内存解析缓冲策略；早播缓冲上限按倍速换算并保留 250ms 余量；仅在前四分之一进度限制早播缓冲，且已知媒体周期时才检查时长；无视频轨时目标缓冲压到 4MB；小窗入口复用判定）。
let VIDEO_PLAYER_STATE_SPEC_NOTIFICATION_ID = 1001
let VIDEO_PLAYER_STATE_SPEC_CHANNEL_ID = "media_playback_channel"
let VIDEO_PLAYER_STATE_SPEC_THEME_COLOR: UInt32 = 0xFFFB7299
let VIDEO_PLAYER_STATE_SPEC_AUDIO_ONLY_TARGET_BUFFER_BYTES = 4 * 1024 * 1024
let VIDEO_PLAYER_STATE_SPEC_LOW_RAM_TARGET_BUFFER_BYTES = 16 * 1024 * 1024
let VIDEO_PLAYER_STATE_SPEC_NORMAL_TARGET_BUFFER_BYTES = 28 * 1024 * 1024
let VIDEO_PLAYER_STATE_SPEC_RESILIENT_TARGET_BUFFER_BYTES = 40 * 1024 * 1024

struct VideoPlayerStateSpecBufferPolicy: Equatable {
    var minBufferMs: Int
    var maxBufferMs: Int
    var bufferForPlaybackMs: Int
    var bufferForPlaybackAfterRebufferMs: Int
    var earlyPlaybackMaxBufferMs: Int
    var targetBufferBytes: Int = VIDEO_PLAYER_STATE_SPEC_NORMAL_TARGET_BUFFER_BYTES
    var backBufferMs: Int = 15_000
}

func resolveVideoPlayerStateSpecBufferPolicy(isOnWifi: Bool, resilient: Bool = false, isLowRamDevice: Bool = false) -> VideoPlayerStateSpecBufferPolicy {
    let baseTargetBytes = isLowRamDevice ? VIDEO_PLAYER_STATE_SPEC_LOW_RAM_TARGET_BUFFER_BYTES : VIDEO_PLAYER_STATE_SPEC_NORMAL_TARGET_BUFFER_BYTES
    let backBufferMs = isLowRamDevice ? 5_000 : 15_000
    var policy = isOnWifi
        ? VideoPlayerStateSpecBufferPolicy(minBufferMs: 10_000, maxBufferMs: isLowRamDevice ? 25_000 : 35_000, bufferForPlaybackMs: 700, bufferForPlaybackAfterRebufferMs: 1_400, earlyPlaybackMaxBufferMs: 6_000, targetBufferBytes: baseTargetBytes, backBufferMs: backBufferMs)
        : VideoPlayerStateSpecBufferPolicy(minBufferMs: 12_000, maxBufferMs: isLowRamDevice ? 30_000 : 40_000, bufferForPlaybackMs: 1_000, bufferForPlaybackAfterRebufferMs: 2_200, earlyPlaybackMaxBufferMs: 4_000, targetBufferBytes: baseTargetBytes, backBufferMs: backBufferMs)
    if resilient {
        policy.minBufferMs = max(policy.minBufferMs, 20_000)
        policy.maxBufferMs = max(policy.maxBufferMs, isLowRamDevice ? 35_000 : 50_000)
        policy.bufferForPlaybackAfterRebufferMs = max(policy.bufferForPlaybackAfterRebufferMs, 2_500)
        policy.earlyPlaybackMaxBufferMs = max(policy.earlyPlaybackMaxBufferMs, 15_000)
        policy.targetBufferBytes = isLowRamDevice
            ? min(VIDEO_PLAYER_STATE_SPEC_NORMAL_TARGET_BUFFER_BYTES, VIDEO_PLAYER_STATE_SPEC_RESILIENT_TARGET_BUFFER_BYTES)
            : VIDEO_PLAYER_STATE_SPEC_RESILIENT_TARGET_BUFFER_BYTES
    }
    return policy
}

func resolveVideoPlayerStateSpecEarlyPlaybackLimitUs(earlyPlaybackMaxBufferMs: Int, bufferForPlaybackMs: Int, bufferForPlaybackAfterRebufferMs: Int, speed: Float) -> Int64 {
    let effectiveSpeed = (speed.isFinite && speed > 0) ? Double(speed) : 1.0
    let requiredBaseMs = Double(max(bufferForPlaybackMs, bufferForPlaybackAfterRebufferMs))
    let requiredUs = Int64(requiredBaseMs * 1_000.0 * effectiveSpeed)
    let targetUs = Int64(Double(earlyPlaybackMaxBufferMs) * 1_000.0 * effectiveSpeed)
    return max(targetUs, requiredUs + 250_000)
}

func shouldLimitVideoPlayerStateSpecEarlyPlayback(positionUs: Int64, durationUs: Int64) -> Bool {
    guard positionUs >= 0, durationUs > 0 else { return false }
    return positionUs < durationUs / 4
}

func shouldLimitVideoPlayerStateSpecEarlyPlaybackForPeriod(hasKnownMediaPeriod: Bool, positionUs: Int64, durationUs: Int64) -> Bool {
    if !hasKnownMediaPeriod { return true }
    return shouldLimitVideoPlayerStateSpecEarlyPlayback(positionUs: positionUs, durationUs: durationUs)
}

func resolveVideoPlayerStateSpecEffectiveTargetBufferBytes(videoTargetBytes: Int, hasVideoTrackSelected: Bool) -> Int {
    guard !hasVideoTrackSelected else { return videoTargetBytes }
    return min(videoTargetBytes, VIDEO_PLAYER_STATE_SPEC_AUDIO_ONLY_TARGET_BUFFER_BYTES)
}

func shouldReuseVideoPlayerStateSpecMiniPlayerAtEntry(isSameVideo: Bool, isMiniMode: Bool, isPlaying: Bool) -> Bool {
    isSameVideo && isMiniMode && isPlaying
}

func resolveVideoPlayerStateSpecLiveBufferPolicy() -> VideoPlayerStateSpecBufferPolicy {
    VideoPlayerStateSpecBufferPolicy(minBufferMs: 2_000, maxBufferMs: 8_000, bufferForPlaybackMs: 500, bufferForPlaybackAfterRebufferMs: 1_500, earlyPlaybackMaxBufferMs: 4_000, targetBufferBytes: VIDEO_PLAYER_STATE_SPEC_AUDIO_ONLY_TARGET_BUFFER_BYTES, backBufferMs: 5_000)
}

func resolveVideoPlayerStateSpecLocalFileBufferPolicy() -> VideoPlayerStateSpecBufferPolicy {
    VideoPlayerStateSpecBufferPolicy(minBufferMs: 1_000, maxBufferMs: 4_000, bufferForPlaybackMs: 250, bufferForPlaybackAfterRebufferMs: 500, earlyPlaybackMaxBufferMs: 2_000, targetBufferBytes: VIDEO_PLAYER_STATE_SPEC_AUDIO_ONLY_TARGET_BUFFER_BYTES, backBufferMs: 30_000)
}