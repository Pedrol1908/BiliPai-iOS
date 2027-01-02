import Foundation

/// 上游 audio/screen/MusicWavySlider.kt 的 Swift 对照：音乐波浪进度滑杆（点击/拖动定位、进度钳制、抖动相位与播放态、松手跳转与条高规格）。
struct MusicWavySliderSpec: Equatable {
    var progress: Float
    var isDragging: Bool
    var isPlaying: Bool
    var animatesWave: Bool
    var barCount: Int = 48
    var barMinHeightDp: Float = 4
    var barMaxHeightDp: Float = 24
}

func resolveMusicWavySliderSpec(positionSeconds: Double, durationSeconds: Double, isDragging: Bool, dragProgress: Float?, isPlaying: Bool, componentMotionEnabled: Bool, reduceMotion: Bool) -> MusicWavySliderSpec {
    let baseProgress: Float
    if let dragProgress = dragProgress, isDragging {
        baseProgress = min(max(dragProgress, 0), 1)
    } else if durationSeconds > 0 {
        baseProgress = Float(min(max(positionSeconds / durationSeconds, 0), 1))
    } else { baseProgress = 0 }
    return MusicWavySliderSpec(progress: baseProgress, isDragging: isDragging, isPlaying: isPlaying, animatesWave: isPlaying && componentMotionEnabled && !reduceMotion)
}

func resolveMusicWavySliderSeekSeconds(progress: Float, durationSeconds: Double) -> Double {
    max(durationSeconds, 0) * Double(min(max(progress, 0), 1))
}

func shouldSnapMusicWavySliderToProgressOnRelease() -> Bool { true }