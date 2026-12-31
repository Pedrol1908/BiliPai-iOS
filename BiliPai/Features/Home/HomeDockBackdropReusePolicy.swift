import Foundation

/// 上游 HomeDockBackdropReusePolicy.kt 的 Swift 对照：首页背景/导航 Dock 复用 Haze 的纯布尔协调规则。
enum HomeDockBackdropReusePolicy {
    static func canReuseHomeDockBackdropSource(isMainHostTop: Bool, isHomeTabSelected: Bool, navSettledNow: Bool, effectiveCardIdle: Bool, cardTransitionGestureActive: Bool, companionVideoDetailVisible: Bool, rootOwnsMovingWallpaper: Bool, navigationWindowVisible: Bool, floatingBackdropDemandActive: Bool) -> Bool {
        isMainHostTop && isHomeTabSelected && navSettledNow && effectiveCardIdle && !cardTransitionGestureActive && !companionVideoDetailVisible && !rootOwnsMovingWallpaper && navigationWindowVisible && !floatingBackdropDemandActive
    }

    static func shouldKeepHomeBackdropRecordingForDock(dockRequestsBackdrop: Bool, mountHomeChromeBackdrop: Bool, homeChromeRecordingAllowed: Bool, isTopLevelActive: Bool, pageOnScreen: Bool, homeFeedUnobscured: Bool, rootOwnsMovingWallpaper: Bool) -> Bool {
        dockRequestsBackdrop && mountHomeChromeBackdrop && homeChromeRecordingAllowed && isTopLevelActive && pageOnScreen && homeFeedUnobscured && !rootOwnsMovingWallpaper
    }

    static func shouldPublishHomeDockBackdropSource(isTopLevelActive: Bool, pageOnScreen: Bool, homeFeedUnobscured: Bool, rootOwnsMovingWallpaper: Bool, recordHomeChromeBackdrop: Bool, sourceReady: Bool) -> Bool {
        isTopLevelActive && pageOnScreen && homeFeedUnobscured && !rootOwnsMovingWallpaper && recordHomeChromeBackdrop && sourceReady
    }

    static func shouldReuseHomeDockHaze(canReuseHomeDockBackdrop: Bool, navigationBackdropCaptureEnabled: Bool, isBottomBarBlurEnabled: Bool, hasDockHazeConsumer: Bool, useSideNavigation: Bool) -> Bool {
        canReuseHomeDockBackdrop && navigationBackdropCaptureEnabled && isBottomBarBlurEnabled && hasDockHazeConsumer && !useSideNavigation
    }

    static func shouldKeepHomeHazeRecordingForDock(dockRequestsHaze: Bool, hasHomeHazeState: Bool, homeChromeRecordingAllowed: Bool, isTopLevelActive: Bool, pageOnScreen: Bool, homeFeedUnobscured: Bool, rootOwnsMovingWallpaper: Bool) -> Bool {
        dockRequestsHaze && hasHomeHazeState && homeChromeRecordingAllowed && isTopLevelActive && pageOnScreen && homeFeedUnobscured && !rootOwnsMovingWallpaper
    }

    static func shouldPublishHomeDockHaze(isTopLevelActive: Bool, pageOnScreen: Bool, homeFeedUnobscured: Bool, rootOwnsMovingWallpaper: Bool, recordHomeHaze: Bool, hazeReady: Bool) -> Bool {
        isTopLevelActive && pageOnScreen && homeFeedUnobscured && !rootOwnsMovingWallpaper && recordHomeHaze && hazeReady
    }

    static func shouldAttachNavigationMainHazeSource(navigationBackdropCaptureEnabled: Bool, isBottomBarBlurEnabled: Bool, hasMainHazeState: Bool, navigationWindowVisible: Bool, isVideoDetailDestination: Bool, recordBottomBarBackdrop: Bool, hasMainHazeConsumer: Bool, reusingHomeHaze: Bool) -> Bool {
        navigationBackdropCaptureEnabled && isBottomBarBlurEnabled && hasMainHazeState && navigationWindowVisible && (!isVideoDetailDestination || recordBottomBarBackdrop) && hasMainHazeConsumer && !reusingHomeHaze
    }
}