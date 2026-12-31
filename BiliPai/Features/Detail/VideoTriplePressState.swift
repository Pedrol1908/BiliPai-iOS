import Foundation

/// 上游 VideoTriplePressState.kt 的 Swift 对照：长按三连蓄力进度与按压状态机（UI 帧驱动由 SwiftUI 层绑定）。
let VIDEO_TRIPLE_HOLD_MILLIS: Int64 = 900
let VIDEO_TRIPLE_CANCEL_MILLIS: Int64 = 180

func resolveVideoTripleHoldProgress(elapsedNanos: Int64) -> Float {
    let elapsed = max(elapsedNanos, 0)
    let total = Float(VIDEO_TRIPLE_HOLD_MILLIS) * 1_000_000
    return min(max(Float(elapsed) / total, 0), 1)
}

final class VideoTriplePressState {
    private(set) var isPressing: Bool = false
    private(set) var progress: Float = 0
    private(set) var completed: Bool = false

    func start() {
        if isPressing { return }
        completed = false
        progress = 0
        isPressing = true
    }

    func release() { isPressing = false }

    func updateProgress(_ value: Float) { progress = min(max(value, 0), 1) }

    func complete() -> Bool {
        if !isPressing || completed || progress < 1 { return false }
        completed = true
        isPressing = false
        return true
    }
}