import Foundation

/// 上游 search/SearchResultPageContent.kt 的 Swift 对照：搜索结果页外观模型（单列/多列网格、卡片动画与计数角标、模糊与转场开关、返回态标记与列表内边距合成）。
struct SearchResultPageAppearanceSpec: Equatable {
    var singleColumn: Bool
    var cardAnimationEnabled: Bool
    var compactVideoStatsOnCover: Bool
    var showOnlineCount: Bool
    var videoGridColumns: Int
    var searchHazeEnabled: Bool
    var effectiveCardTransitionEnabled: Bool
    var isReturningFromVideoDetail: Bool
    var isQuickReturningFromVideoDetail: Bool
}

func resolveSearchResultPageAppearanceSpec(singleColumn: Bool, cardAnimationEnabled: Bool, compactVideoStatsOnCover: Bool, showOnlineCount: Bool, videoGridColumns: Int, searchHazeEnabled: Bool, effectiveCardTransitionEnabled: Bool, isReturningFromVideoDetail: Bool, isQuickReturningFromVideoDetail: Bool) -> SearchResultPageAppearanceSpec {
    SearchResultPageAppearanceSpec(singleColumn: singleColumn, cardAnimationEnabled: cardAnimationEnabled && !isReturningFromVideoDetail, compactVideoStatsOnCover: compactVideoStatsOnCover, showOnlineCount: showOnlineCount, videoGridColumns: max(videoGridColumns, 1), searchHazeEnabled: searchHazeEnabled, effectiveCardTransitionEnabled: effectiveCardTransitionEnabled, isReturningFromVideoDetail: isReturningFromVideoDetail, isQuickReturningFromVideoDetail: isQuickReturningFromVideoDetail)
}

func resolveSearchResultListPaddingSpec(topDp: Float, bottomDp: Float, horizontalDp: Float) -> (top: Float, bottom: Float, horizontal: Float) {
    (max(topDp, 0), max(bottomDp, 0), max(horizontalDp, 0))
}