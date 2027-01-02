import Foundation

/// 上游 bangumi/ui/player/BangumiLargeScreenLayout.kt 的 Swift 对照：番剧播放页大屏布局（宽屏双栏与折叠屏铰链侧判定、铰链视差、回退磨砂面板与内容深色主题）。
enum BangumiLargeScreenLayoutMode: String, CaseIterable, Equatable { case single, sideBySide, hingeSplit }

struct BangumiLargeScreenLayoutSpec: Equatable {
    var mode: BangumiLargeScreenLayoutMode
    var videoPaneWidthFraction: Float
    var usesHingeParallax: Bool
    var usesFallbackFrostedPane: Bool
    var contentUsesDarkTheme: Bool
}

func resolveBangumiLargeScreenLayoutSpec(windowWidthDp: Float, windowHeightDp: Float, isLandscape: Bool, hasHinge: Bool) -> BangumiLargeScreenLayoutSpec {
    if hasHinge && windowWidthDp >= 600 {
        return BangumiLargeScreenLayoutSpec(mode: .hingeSplit, videoPaneWidthFraction: 0.5, usesHingeParallax: true, usesFallbackFrostedPane: false, contentUsesDarkTheme: true)
    }
    if isLandscape && windowWidthDp >= 840 {
        return BangumiLargeScreenLayoutSpec(mode: .sideBySide, videoPaneWidthFraction: 0.62, usesHingeParallax: false, usesFallbackFrostedPane: true, contentUsesDarkTheme: true)
    }
    let _ = windowHeightDp
    return BangumiLargeScreenLayoutSpec(mode: .single, videoPaneWidthFraction: 1, usesHingeParallax: false, usesFallbackFrostedPane: false, contentUsesDarkTheme: true)
}

func shouldSplitBangumiPlayerIntoSidePanes(mode: BangumiLargeScreenLayoutMode) -> Bool { mode != .single }