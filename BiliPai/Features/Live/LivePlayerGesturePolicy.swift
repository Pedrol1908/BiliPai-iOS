import Foundation

/// 上游 LivePlayerGesturePolicy.kt 的 Swift 对照：直播播放器手势策略。
struct LivePlayerGesturePolicy: Equatable {
    let doubleTapPlayback: Bool
    let centerDragFullscreen: Bool

    static let shared = LivePlayerGesturePolicy(doubleTapPlayback: false, centerDragFullscreen: true)
}

enum LivePlayerGestureResolver {
    static func shouldToggleFullscreenForDrag(dragY: Float, threshold: Float, isFullscreen: Bool, reverse: Bool) -> Bool {
        if abs(dragY) <= threshold { return false }
        let entering = (dragY < 0) != reverse
        return entering != isFullscreen
    }
}
