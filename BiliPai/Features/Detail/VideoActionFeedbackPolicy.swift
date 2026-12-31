import Foundation

/// 上游 VideoActionFeedbackPolicy.kt 的 Swift 对照：视频反馈锚点/位置、关注与三连提交可用条件。
enum VideoFeedbackAnchor: Equatable { case bottomCenter, bottomTrailing, centerOverlay }
enum VideoFeedbackEmphasis: Equatable { case standard, emphasized }
struct VideoFeedbackPlacement: Equatable { let anchor: VideoFeedbackAnchor; let bottomInsetDp: Int; let sideInsetDp: Int; var emphasis: VideoFeedbackEmphasis = .standard }

enum VideoActionFeedbackPolicy {
    static func canSubmitVideoFollowAction(statusKnown: Bool, isFollowing: Bool, isSubmitting: Bool) -> Bool {
        statusKnown && !isFollowing && !isSubmitting
    }

    static func canSubmitVideoTripleAction(statusKnown: Bool, isLiked: Bool, isCoined: Bool, isFavorited: Bool, isSubmitting: Bool) -> Bool {
        statusKnown && !isSubmitting && !(isLiked && isCoined && isFavorited)
    }

    static func resolveVideoFeedbackPlacement(isFullscreen: Bool, isLandscape: Bool, bottomInsetDp: Int) -> VideoFeedbackPlacement {
        if isFullscreen && isLandscape {
            return VideoFeedbackPlacement(anchor: .bottomTrailing, bottomInsetDp: bottomInsetDp, sideInsetDp: bottomInsetDp, emphasis: .standard)
        }
        return VideoFeedbackPlacement(anchor: .bottomCenter, bottomInsetDp: bottomInsetDp, sideInsetDp: 0, emphasis: .standard)
    }

    static func resolveLikeBurstPlacement(bottomInsetDp: Int = 0) -> VideoFeedbackPlacement {
        VideoFeedbackPlacement(anchor: .bottomTrailing, bottomInsetDp: bottomInsetDp + 64, sideInsetDp: 16, emphasis: .emphasized)
    }

    static func resolveQualityReminderPlacement() -> VideoFeedbackPlacement {
        VideoFeedbackPlacement(anchor: .centerOverlay, bottomInsetDp: 0, sideInsetDp: 0, emphasis: .emphasized)
    }
}