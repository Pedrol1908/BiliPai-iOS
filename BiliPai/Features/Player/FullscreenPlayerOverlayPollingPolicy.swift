import Foundation

/// 上游 FullscreenPlayerOverlayPollingPolicy.kt 的 Swift 对照：全屏控制栏自动隐藏条件。
enum FullscreenGestureMode: Equatable {
    case none, seeking, brightness, volume
}

enum FullscreenPlayerOverlayPollingPolicy {
    static func shouldAutoHideFullscreenControls(showControls: Bool, gestureMode: FullscreenGestureMode, isPlaying: Bool) -> Bool {
        showControls && gestureMode == .none && isPlaying
    }
}