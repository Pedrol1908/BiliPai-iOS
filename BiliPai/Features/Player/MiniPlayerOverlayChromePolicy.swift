import Foundation

/// 上游 MiniPlayerOverlayChromePolicy.kt 的 Swift 对照：迷你播放器控制层可见性、进度条透明度与按钮布局。
struct MiniPlayerOverlayChrome: Equatable { let showHeaderChrome: Bool; let showCenterControls: Bool; let showProgressBar: Bool; let progressBarAlpha: Float }
struct MiniPlayerControlLayout: Equatable { let showCloseButton: Bool; let showExpandButton: Bool; let showBottomTransport: Bool; let showHeaderTransport: Bool; let showSeekButtons: Bool }

enum MiniPlayerOverlayChromePolicy {
    static func resolveOverlayChrome(showControls: Bool, isDraggingPosition: Bool, isResizing: Bool) -> MiniPlayerOverlayChrome {
        let transportVisible = showControls && !isDraggingPosition && !isResizing
        return MiniPlayerOverlayChrome(showHeaderChrome: showControls || isDraggingPosition || isResizing, showCenterControls: transportVisible, showProgressBar: true, progressBarAlpha: transportVisible ? 1 : 0.46)
    }

    static func resolveControlLayout(widthDp: Float, heightDp: Float, seekEnabled: Bool) -> MiniPlayerControlLayout {
        let bottomTransport = heightDp >= 104
        return MiniPlayerControlLayout(showCloseButton: widthDp >= 96, showExpandButton: widthDp >= (bottomTransport ? 144 : 192), showBottomTransport: bottomTransport, showHeaderTransport: !bottomTransport && widthDp >= 144, showSeekButtons: bottomTransport && widthDp >= 184 && seekEnabled)
    }
}