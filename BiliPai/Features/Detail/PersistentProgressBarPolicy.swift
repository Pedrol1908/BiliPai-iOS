import Foundation

/// 上游 video/ui/overlay/PersistentProgressBar.kt 的 Swift 对照：常驻底部进度条进度比例（时长无效归零、钳制 0...1）。
func resolvePersistentProgressFraction(current: Int64, duration: Int64) -> Float {
    guard duration > 0 else { return 0 }
    let fraction = Float(current) / Float(duration)
    return min(max(fraction, 0), 1)
}

func shouldDrawPersistentProgress(current: Int64, duration: Int64) -> Bool {
    duration > 0 && resolvePersistentProgressFraction(current: current, duration: duration) > 0
}