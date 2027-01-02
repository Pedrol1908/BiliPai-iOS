import Foundation

/// 上游 video/ui/overlay/VideoPlayerProgressContent.kt 的 Swift 对照：播放进度内容（当前/总时长/剩余时间文案、拖动状态、进度百分比与滑块预览）。
struct VideoPlayerProgressContentSpec: Equatable {
    var positionSeconds: Double
    var durationSeconds: Double
    var progress: Float
    var isDragging: Bool
    var currentTimeLabel: String
    var durationLabel: String
    var remainingLabel: String
    var usesPreciseFont: Bool = true
}

func formatPlaybackProgressTime(_ seconds: Double) -> String {
    let total = max(Int(seconds.rounded(.down)), 0)
    if total >= 3600 { return String(format: "%d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60) }
    return String(format: "%d:%02d", total / 60, total % 60)
}

func resolveVideoPlayerProgressContentSpec(positionSeconds: Double, durationSeconds: Double, dragProgress: Float?, isDragging: Bool) -> VideoPlayerProgressContentSpec {
    let duration = max(durationSeconds, 0)
    let effective: Double = isDragging ? duration * Double(min(max(dragProgress ?? 0, 0), 1)) : max(positionSeconds, 0)
    let clampedPos = min(max(effective, 0), max(duration, 0))
    let progress = duration > 0 ? Float(clampedPos / duration) : 0
    return VideoPlayerProgressContentSpec(positionSeconds: clampedPos, durationSeconds: duration, progress: progress, isDragging: isDragging, currentTimeLabel: formatPlaybackProgressTime(clampedPos), durationLabel: formatPlaybackProgressTime(duration), remainingLabel: "-" + formatPlaybackProgressTime(max(duration - clampedPos, 0)))
}