import Foundation

/// 上游 AudioNowPlayingVisibilityPolicy.kt 的 Swift 对照：听视频悬浮条路由冲突与可见性判定。
enum AudioNowPlayingVisibilityPolicy {
    static func isAudioNowPlayingPlayerDestination(route: String?) -> Bool {
        guard let route else { return false }
        let base = route.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? ""
        return base.hasPrefix("video/") || base.hasPrefix("bangumi/play") || base == "live" || base.hasPrefix("live/") || base == "story" || base.hasPrefix("offline") || base.hasPrefix("native_music")
    }

    static func hasAudioNowPlayingConflictingBottomBarDestination(route: String?) -> Bool {
        guard let route else { return false }
        let base = route.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? ""
        return base.hasPrefix("dynamic_detail/") || base.hasPrefix("article/") || base.hasPrefix("comment_detail/") || base.hasPrefix("chat/") || base.hasPrefix("bangumi/")
    }

    static func resolveAudioNowPlayingVisible(sessionActive: Bool, isOnAudioModeScreen: Bool, isInPipMode: Bool, hasCurrentItem: Bool, barEnabled: Bool, isInMiniMode: Bool = false, isVideoDetailDestination: Bool = false, isLandscape: Bool = false, isPlayerDestination: Bool = false, isTabletLayout: Bool = false, hasOwnBottomBar: Bool = false) -> Bool {
        barEnabled && sessionActive && !isOnAudioModeScreen && !isInPipMode && !isInMiniMode && hasCurrentItem && !isVideoDetailDestination && (!isLandscape || isTabletLayout) && !isPlayerDestination && !hasOwnBottomBar
    }
}