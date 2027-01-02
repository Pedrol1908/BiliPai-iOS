import Foundation

/// 上游 nearby/NearbyRemotePlaybackBanner.kt 的 Swift 对照：附近远端播放顶部浮条（实时跳秒 1s/speed 钳制 0.25..4 与 400..1000ms、5 类浮条 key 与设备/媒体图标语义）。
func resolveNearbyLiveTickDelayMsSpec(speed: Float) -> Int64 {
    let safeSpeed = min(max(speed, 0.25), 4)
    return Int64(min(max(1000 / safeSpeed, 400), 1000))
}

func shouldAdvanceNearbyLivePlaybackSpec(isLive: Bool, playing: Bool, visualActive: Bool) -> Bool {
    !isLive && playing && visualActive
}

func resolveNearbyTopOverlayKeySpec(kind: String, stateId: String = "", peerPin: String = "", contentKey: String = "") -> String {
    switch kind {
    case "TRANSFER": return "transfer"
    case "FAILURE_NOTICE": return "failure:\(stateId)"
    case "PREFERENCE_HINT": return "pref:\(stateId)"
    case "REMOTE_PLAYBACK": return "remote:\(peerPin):\(contentKey)"
    default: return "none"
    }
}

func nearbyDeviceIconNameSpec(formFactor: String) -> String {
    formFactor == "TV" ? "tv" : "devices"
}

func nearbyMediaIconNameSpec(isBangumi: Bool, isLive: Bool, audioOnly: Bool) -> String {
    if isBangumi { return "movie" }
    if isLive { return "liveTv" }
    if audioOnly { return "headphones" }
    return "smartDisplay"
}