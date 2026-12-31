import Foundation

/// 上游 VideoPlayerUiLayoutPolicy.kt 的 Swift 对照：播放器手势/恢复按钮/长按徽标尺寸与矮窗口收紧策略。
struct VideoPlayerUiLayoutPolicy: Equatable {
    var gestureOverlaySizeDp: Int
    var gestureIconSizeDp: Int
    var seekFeedbackSizeDp: Int
    var gestureBoundaryPaddingDp: Int
    var restoreButtonBottomOffsetDp: Int
    var restoreButtonHorizontalPaddingDp: Int
    var restoreButtonVerticalPaddingDp: Int
    var restoreButtonIconSizeDp: Int
    var longPressBadgeHorizontalPaddingDp: Int
    var longPressBadgeVerticalPaddingDp: Int
    var compactWindowHeight: Bool = false
    var seekCancelHintOffsetDp: Int = 96
}

enum VideoPlayerUiLayoutPolicyResolver {
    static func resolveVideoPlayerUiLayoutPolicy(widthDp: Int, windowHeightDp: Int = Int.max) -> VideoPlayerUiLayoutPolicy {
        let widthPolicy: VideoPlayerUiLayoutPolicy
        if widthDp < 240 {
            widthPolicy = VideoPlayerUiLayoutPolicy(gestureOverlaySizeDp: 96, gestureIconSizeDp: 36, seekFeedbackSizeDp: 84, gestureBoundaryPaddingDp: 16, restoreButtonBottomOffsetDp: 72, restoreButtonHorizontalPaddingDp: 12, restoreButtonVerticalPaddingDp: 6, restoreButtonIconSizeDp: 14, longPressBadgeHorizontalPaddingDp: 16, longPressBadgeVerticalPaddingDp: 10)
        } else if widthDp >= 1600 {
            widthPolicy = VideoPlayerUiLayoutPolicy(gestureOverlaySizeDp: 140, gestureIconSizeDp: 56, seekFeedbackSizeDp: 112, gestureBoundaryPaddingDp: 28, restoreButtonBottomOffsetDp: 116, restoreButtonHorizontalPaddingDp: 20, restoreButtonVerticalPaddingDp: 10, restoreButtonIconSizeDp: 18, longPressBadgeHorizontalPaddingDp: 24, longPressBadgeVerticalPaddingDp: 14)
        } else if widthDp >= 840 {
            widthPolicy = VideoPlayerUiLayoutPolicy(gestureOverlaySizeDp: 132, gestureIconSizeDp: 52, seekFeedbackSizeDp: 108, gestureBoundaryPaddingDp: 26, restoreButtonBottomOffsetDp: 112, restoreButtonHorizontalPaddingDp: 18, restoreButtonVerticalPaddingDp: 9, restoreButtonIconSizeDp: 17, longPressBadgeHorizontalPaddingDp: 22, longPressBadgeVerticalPaddingDp: 13)
        } else {
            widthPolicy = VideoPlayerUiLayoutPolicy(gestureOverlaySizeDp: 120, gestureIconSizeDp: 48, seekFeedbackSizeDp: 100, gestureBoundaryPaddingDp: 24, restoreButtonBottomOffsetDp: 100, restoreButtonHorizontalPaddingDp: 16, restoreButtonVerticalPaddingDp: 8, restoreButtonIconSizeDp: 16, longPressBadgeHorizontalPaddingDp: 20, longPressBadgeVerticalPaddingDp: 12)
        }
        if windowHeightDp <= 0 || windowHeightDp >= 480 { return widthPolicy }
        let veryShort = windowHeightDp < 320
        var compact = widthPolicy
        compact.compactWindowHeight = true
        compact.gestureOverlaySizeDp = min(widthPolicy.gestureOverlaySizeDp, veryShort ? 80 : 96)
        compact.gestureIconSizeDp = min(widthPolicy.gestureIconSizeDp, 36)
        compact.seekFeedbackSizeDp = min(widthPolicy.seekFeedbackSizeDp, veryShort ? 64 : 84)
        compact.gestureBoundaryPaddingDp = min(widthPolicy.gestureBoundaryPaddingDp, veryShort ? 12 : 16)
        compact.restoreButtonBottomOffsetDp = min(widthPolicy.restoreButtonBottomOffsetDp, 72)
        compact.seekCancelHintOffsetDp = veryShort ? 32 : 48
        return compact
    }
}