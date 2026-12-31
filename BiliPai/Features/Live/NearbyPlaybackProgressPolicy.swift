import Foundation

/// 上游 nearby/NearbyPlaybackProgress.kt 的 Swift 对照：对端播放进度合理区间、按时间戳估算进度、时长格式与确定性主叫方向。
struct NearbyPlaybackVideo: Equatable {
    let isLive: Bool
    let positionMs: Int64
    let speed: Double
    let playing: Bool
    let updatedAtMs: Int64

    init(isLive: Bool = false, positionMs: Int64 = 0, speed: Double = 1.0, playing: Bool = false, updatedAtMs: Int64 = 0) {
        self.isLive = isLive
        self.positionMs = positionMs
        self.speed = speed
        self.playing = playing
        self.updatedAtMs = updatedAtMs
    }
}

func nearbyPlaybackPositionMatches(video: NearbyPlaybackVideo, positionMs: Int64, elapsedMs: Int64) -> Bool {
    if video.isLive { return true }
    if positionMs < 0 { return false }
    let lower = max(video.positionMs - 3_000, 0)
    let upper = Double(video.positionMs) + Double(max(elapsedMs, 0)) * video.speed + 3_000.0
    return positionMs >= lower && Double(positionMs) <= upper
}

func estimateNearbyPlaybackPositionMs(video: NearbyPlaybackVideo, nowWallMs: Int64) -> Int64 {
    if video.isLive { return 0 }
    if !video.playing || video.updatedAtMs <= 0 { return max(video.positionMs, 0) }
    let deltaMs = min(max(nowWallMs - video.updatedAtMs, 0), 60_000)
    return max(video.positionMs + Int64(Double(deltaMs) * video.speed), 0)
}

func formatNearbyDuration(positionMs: Int64) -> String {
    let totalSeconds = max(positionMs, 0) / 1000
    let hours = totalSeconds / 3600
    let minutes = (totalSeconds % 3600) / 60
    let seconds = totalSeconds % 60
    if hours > 0 { return String(format: "%lld:%02lld:%02lld", hours, minutes, seconds) }
    return String(format: "%02lld:%02lld", minutes, seconds)
}

func shouldInitiateNearbyAutoConnect(ownPin: String, peerPin: String) -> Bool {
    !ownPin.isEmpty && !peerPin.isEmpty && ownPin < peerPin
}