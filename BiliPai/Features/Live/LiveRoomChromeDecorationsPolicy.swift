import Foundation

/// 上游 live/LiveRoomChromeDecorations.kt 的 Swift 对照：直播间顶栏装饰（礼物入口、榜单入口、关注与粉丝徽标、颜色过渡与可见性）。
struct LiveRoomChromeDecorationsSpec: Equatable {
    var showsGiftEntry: Bool
    var showsRankEntry: Bool
    var showsFollowBadge: Bool
    var showsGuardBadge: Bool
    var usesAnimatedColorTransition: Bool
    var backgroundAlpha: Float
}

func resolveLiveRoomChromeDecorationsSpec(visible: Bool, hasGift: Bool, hasRank: Bool, followed: Bool, hasGuard: Bool, componentMotionEnabled: Bool, reduceMotion: Bool) -> LiveRoomChromeDecorationsSpec {
    let motion = componentMotionEnabled && !reduceMotion
    return LiveRoomChromeDecorationsSpec(showsGiftEntry: visible && hasGift, showsRankEntry: visible && hasRank, showsFollowBadge: followed, showsGuardBadge: hasGuard, usesAnimatedColorTransition: motion, backgroundAlpha: visible ? 1 : 0)
}

func shouldShowLiveRoomChromeDecorations(controlsVisible: Bool, isLandscape: Bool) -> Bool { controlsVisible && isLandscape }