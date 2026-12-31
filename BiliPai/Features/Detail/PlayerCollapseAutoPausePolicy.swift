import Foundation

/// 上游 PlayerCollapseAutoPausePolicy.kt 的 Swift 对照：下滑折叠自动暂停/展开恢复与布局折叠判定。
enum PlayerCollapseAutoPausePolicy {
    private static func resolveIsPlayerCollapsed(swipeHidePlayerEnabled: Bool, playerHeightOffsetPx: Float, videoHeightPx: Float) -> Bool {
        swipeHidePlayerEnabled && videoHeightPx > 0 && playerHeightOffsetPx <= -videoHeightPx * 0.5
    }

    static func resolveIsPlaybackPausedForInlineLayout(isPlaybackPaused: Bool, wasAutoPausedByCollapse: Bool) -> Bool {
        isPlaybackPaused && !wasAutoPausedByCollapse
    }

    static func resolvePlayerCollapsedForAutoPause(swipeHidePlayerEnabled: Bool, playerHeightOffsetPx: Float, videoHeightPx: Float, compactForCommentTab: Bool, restoreRequested: Bool = false) -> Bool {
        if restoreRequested { return false }
        return compactForCommentTab || resolveIsPlayerCollapsed(swipeHidePlayerEnabled: swipeHidePlayerEnabled, playerHeightOffsetPx: playerHeightOffsetPx, videoHeightPx: videoHeightPx)
    }

    static func shouldAutoPauseOnPlayerCollapse(autoPauseEnabled: Bool, isPlayerCollapsed: Bool, isPlaying: Bool, isPortraitFullscreen: Bool = false) -> Bool {
        autoPauseEnabled && isPlayerCollapsed && isPlaying && !isPortraitFullscreen
    }

    static func shouldAutoResumeOnPlayerExpand(autoPauseEnabled: Bool, isPlayerCollapsed: Bool, wasAutoPausedByCollapse: Bool, isPortraitFullscreen: Bool = false) -> Bool {
        autoPauseEnabled && (!isPlayerCollapsed || isPortraitFullscreen) && wasAutoPausedByCollapse
    }
}