import Foundation

/// 上游 bangumi/ui/player/BangumiCommentPanel.kt 的 Swift 对照：番剧播放器评论面板（46dp 头高、玻璃/渐进模糊/实色头三态、排序栏滚动隐藏与标题折叠进度）。
struct BangumiCommentPanelSpec: Equatable {
    var floatingHeader: Bool
    var usesLiquidGlassBackdrop: Bool
    var usesHaze: Bool
    var headerHeightDp: Float
    var hideSortDock: Bool
    var titleCollapseProgress: Float
    var visibleHeaderHeightDp: Float
}

func resolveBangumiCommentPanelSpec(liquidGlassEnabled: Bool, progressiveTopBlurEnabled: Bool, progressiveTopFadeEnabled: Bool, headerBlurEnabled: Bool, commentBarGlassEnabled: Bool, hideSortDock: Bool, collapsePx: Float, maxCollapsePx: Float, listAtTop: Bool) -> BangumiCommentPanelSpec {
    let progressiveHeader = liquidGlassEnabled && progressiveTopBlurEnabled && !headerBlurEnabled
    let solidHeader = liquidGlassEnabled && progressiveTopFadeEnabled && !headerBlurEnabled
    let floating = liquidGlassEnabled || progressiveHeader || solidHeader
    let usesBackdrop = liquidGlassEnabled || progressiveHeader || commentBarGlassEnabled
    let needsHaze = !liquidGlassEnabled && headerBlurEnabled
    let maxPx = max(maxCollapsePx, 0)
    let raw = maxPx > 0 ? min(max(collapsePx / maxPx, 0), 1) : 0
    let progress = listAtTop ? 0 : raw
    return BangumiCommentPanelSpec(floatingHeader: floating, usesLiquidGlassBackdrop: usesBackdrop, usesHaze: needsHaze, headerHeightDp: 46, hideSortDock: hideSortDock, titleCollapseProgress: progress, visibleHeaderHeightDp: 46 * (1 - progress))
}

func isBangumiCommentListAtTop(firstVisibleIndex: Int, firstVisibleOffset: Int) -> Bool { firstVisibleIndex == 0 && firstVisibleOffset <= 0 }