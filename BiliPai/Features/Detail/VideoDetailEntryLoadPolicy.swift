import Foundation

/// 上游 VideoDetailEntryLoadPolicy.kt 的 Swift 对照：详情入场过渡完成、播放就绪与播放器宿主挂载门控。
enum VideoDetailEntryWorkPhase: Int, Comparable {
    case none = 0, playback = 1, full = 2
    static func < (lhs: VideoDetailEntryWorkPhase, rhs: VideoDetailEntryWorkPhase) -> Bool { lhs.rawValue < rhs.rawValue }
}

enum VideoDetailEntryLoadPolicy {
    static let transitionFinishTimeoutBufferMs = 80

    static func shouldDeferContentUntilEntryTransitionFinished(transitionEnabled: Bool, detailShellSharedBoundsEnabled: Bool, isReturningFromDetail: Bool = false, hasNavigationTransitionScope: Bool = false) -> Bool {
        if hasNavigationTransitionScope { return true }
        if isReturningFromDetail { return false }
        return transitionEnabled && detailShellSharedBoundsEnabled
    }

    static func isPlaybackReady(reuseFromMiniPlayerAtEntry: Bool, entryTransitionFinished: Bool, entryWorkPhase: VideoDetailEntryWorkPhase) -> Bool {
        reuseFromMiniPlayerAtEntry || (entryTransitionFinished && entryWorkPhase >= .playback)
    }

    static func isTransitionFinished(deferLoad: Bool, isSharedTransitionActive: Bool, isNavEnterTransitionRunning: Bool) -> Bool {
        if !deferLoad { return true }
        return !isSharedTransitionActive && !isNavEnterTransitionRunning
    }

    static func shouldMarkTransitionFinished(hasObservedActiveTransition: Bool, isSharedTransitionActive: Bool, isNavEnterTransitionRunning: Bool) -> Bool {
        if isSharedTransitionActive || isNavEnterTransitionRunning { return false }
        return hasObservedActiveTransition
    }

    static func resolveTransitionFallbackTimeoutMillis(morphDurationMillis: Int, bufferMillis: Int = transitionFinishTimeoutBufferMs) -> Int {
        max(morphDurationMillis, 0) + max(bufferMillis, 0)
    }

    static func shouldFinishNavigationEntry(isNavigationRunning: Bool, isEntryTop: Bool, isSharedTransitionActive: Bool, isLegacyNavRunning: Bool, isHeroSettled: Bool) -> Bool {
        !isNavigationRunning && isEntryTop && !isSharedTransitionActive && !isLegacyNavRunning && isHeroSettled
    }

    static func shouldMountPlayerHost(alreadyMounted: Bool, deferEntryLoad: Bool, entryPlaybackReady: Bool, hasResidentCover: Bool, preserveLivePlayer: Bool) -> Bool {
        alreadyMounted || !deferEntryLoad || entryPlaybackReady || !hasResidentCover || preserveLivePlayer
    }
}