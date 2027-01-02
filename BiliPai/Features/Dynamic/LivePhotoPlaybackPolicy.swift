import Foundation

/// 上游 dynamic/components/LivePhotoPlayback.kt 的 Swift 对照：动态实况照片播放（点击切换播放/暂停、循环播放、生命周期暂停、错误恢复与本地图作占位）。
struct LivePhotoPlaybackSpec: Equatable {
    var isPlaying: Bool
    var loops: Bool = true
    var muted: Bool = false
    var pausesOnLifecyclePause: Bool = true
    var showsPosterWhilePaused: Bool = true
    var errorMessage: String?
}

func shouldStartLivePhotoPlaybackOnTap(isPlaying: Bool, isReady: Bool) -> Bool { !isPlaying && isReady }

func resolveLivePhotoPlaybackSpec(isPlaying: Bool, lifecycleResumed: Bool, errorMessage: String?) -> LivePhotoPlaybackSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let playing = isPlaying && lifecycleResumed && trimmed.isEmpty
    return LivePhotoPlaybackSpec(isPlaying: playing, errorMessage: trimmed.isEmpty ? nil : trimmed)
}

func resolveLivePhotoLifecycleOutcome(lifecycleResumed: Bool) -> String { lifecycleResumed ? "RESUME" : "PAUSE" }