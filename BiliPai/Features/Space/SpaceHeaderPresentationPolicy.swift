import Foundation

/// 上游 SpaceHeaderPresentationPolicy.kt 的 Swift 对照：空间头部关注按钮文案、置顶栏渐隐、Banner 缩放/模糊与触感档位。
let SPACE_PINNED_TOP_CHROME_FADE_RANGE_PX = 120
let SPACE_BANNER_MAX_SCROLL_SCALE: Float = 1.25
let SPACE_BANNER_MAX_SCROLL_BLUR_DP: Float = 18
let SPACE_BANNER_MAX_PULL_BLUR_DP: Float = 24
let SPACE_BANNER_SCROLL_EFFECT_RANGE_DP: Float = 110
let SPACE_BANNER_PULL_EFFECT_RANGE_DP: Float = 96
let SPACE_BANNER_MAX_PULL_OFFSET_DP: Float = 116
let SPACE_BANNER_ZOOM_HAPTIC_STEPS = 4

struct SpaceBannerScrollEffect: Equatable {
    let scale: Float
    let blurRadiusDp: Float
}

enum SpaceHeaderPresentationPolicy {
    static func resolveSpaceFollowActionLabel(isOwner: Bool, relationStatus: Int = 0, isFollowed: Bool = false) -> String {
        if isOwner { return "编辑资料" }
        if relationStatus == 128 { return "移除黑名单" }
        if !isFollowed { return "关注" }
        switch relationStatus {
        case 1: return "悄悄关注"
        case 4, 6: return "已互关"
        case -10: return "特别关注"
        default: return "已关注"
        }
    }

    static func resolveSpacePinnedTopChromeScrim(firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int, fadeRangePx: Int = SPACE_PINNED_TOP_CHROME_FADE_RANGE_PX) -> Float {
        if firstVisibleItemIndex > 0 { return 1 }
        if fadeRangePx <= 0 { return 0 }
        return min(max(Float(firstVisibleItemScrollOffset) / Float(fadeRangePx), 0), 1)
    }

    static func resolveSpaceBannerAlignmentBias(dy: Float) -> Float {
        min(max(dy, -1), 1)
    }

    private static func resolveSpaceBannerRawProgress(offsetPx: Float, rangePx: Float) -> Float {
        if rangePx <= 0 || offsetPx <= 0 { return 0 }
        if !offsetPx.isFinite { return 1 }
        return min(max(offsetPx / rangePx, 0), 1)
    }

    static func resolveSpaceBannerZoomHapticStep(scrollOffsetPx: Float, scrollRangePx: Float, pullDownPx: Float = 0, pullRangePx: Float = 0, steps: Int = SPACE_BANNER_ZOOM_HAPTIC_STEPS) -> Int {
        if steps <= 0 { return 0 }
        let raw = max(resolveSpaceBannerRawProgress(offsetPx: scrollOffsetPx, rangePx: scrollRangePx), resolveSpaceBannerRawProgress(offsetPx: pullDownPx, rangePx: pullRangePx))
        return min(max(Int(raw * Float(steps)), 0), steps)
    }

    static func resolveSpaceBannerScrollEffect(scrollOffsetPx: Float, scrollRangePx: Float, pullDownPx: Float = 0, pullRangePx: Float = 0, heroHeightPx: Float = 0, scaleEnabled: Bool = true, blurEnabled: Bool = true) -> SpaceBannerScrollEffect {
        let rawScroll = resolveSpaceBannerRawProgress(offsetPx: scrollOffsetPx, rangePx: scrollRangePx)
        let rawPull = resolveSpaceBannerRawProgress(offsetPx: pullDownPx, rangePx: pullRangePx)
        let scrollProgress = 1 - (1 - rawScroll) * (1 - rawScroll)
        let pullProgress = 1 - (1 - rawPull) * (1 - rawPull)
        let minFillScale: Float
        if pullDownPx > 0 && heroHeightPx > 0 { minFillScale = (heroHeightPx + pullDownPx) / heroHeightPx } else { minFillScale = 1 }
        let zoomScale = 1 + (SPACE_BANNER_MAX_SCROLL_SCALE - 1) * max(scrollProgress, pullProgress)
        let scale = scaleEnabled ? max(zoomScale, minFillScale) : minFillScale
        let blurRadiusDp = blurEnabled ? max(SPACE_BANNER_MAX_SCROLL_BLUR_DP * scrollProgress, SPACE_BANNER_MAX_PULL_BLUR_DP * pullProgress) : 0
        return SpaceBannerScrollEffect(scale: scale, blurRadiusDp: blurRadiusDp)
    }
}