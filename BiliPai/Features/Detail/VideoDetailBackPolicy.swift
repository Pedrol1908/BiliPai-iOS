import Foundation

/// 上游 VideoDetailBackPolicy.kt 的 Swift 对照：详情页本地返回目标决策。
enum VideoDetailLocalBackTarget: Equatable { case navigateBack, exitLandscapeFullscreen, exitPortraitFullscreen, exitTheaterMode, showLandscapeComments, navigateBackKeepLandscape }
enum ContinuousPlayerPhase: Equatable { case inline, fullscreen, awaitingPortrait }

enum VideoDetailBackPolicy {
    static func resolveLocalBackTarget(isLandscapeFullscreen: Bool, isPortraitFullscreen: Bool, directPortraitEntry: Bool = false, continuousPlayerPhase: ContinuousPlayerPhase? = nil, landscapeBackShowsComments: Bool = false, canShowLandscapeComments: Bool = false, landscapeCommentsVisible: Bool = false, isTheaterModeActive: Bool = false) -> VideoDetailLocalBackTarget {
        if isPortraitFullscreen && !directPortraitEntry { return .exitPortraitFullscreen }
        if landscapeBackShowsComments && isLandscapeFullscreen && canShowLandscapeComments && (continuousPlayerPhase == nil || continuousPlayerPhase == .fullscreen) {
            return landscapeCommentsVisible ? .navigateBackKeepLandscape : .showLandscapeComments
        }
        if isPortraitFullscreen && directPortraitEntry && !isLandscapeFullscreen && continuousPlayerPhase == .awaitingPortrait {
            return .navigateBack
        }
        if let phase = continuousPlayerPhase, phase != .inline { return .exitLandscapeFullscreen }
        if isLandscapeFullscreen { return .exitLandscapeFullscreen }
        if isTheaterModeActive { return .exitTheaterMode }
        return .navigateBack
    }
}