import Foundation

/// 上游 search/SearchTrendingScreen.kt 的 Swift 对照：热搜页（加载中显 10 项骨架并不启用模糊；空列表且报错时可点击整页刷新并回退 w8h_search_trending_err；横幅 1125:528 等比；列表顶部/底部内边距叠加原 padding 且底部 +24dp；行内边距 18/18、排名与标题 18dp 间距、右侧槽 28dp 宽且图标 24x18、直播角标用 error 色、副标题仅非空显示、分割线起始缩进 78dp 且 outlineVariant alpha 0.35；渲染键 keyword_ 前缀按 resolveCommonListRenderKeys 去重）。
let SEARCH_TRENDING_BANNER_ASPECT_WIDTH: Float = 1125
let SEARCH_TRENDING_BANNER_ASPECT_HEIGHT: Float = 528
let SEARCH_TRENDING_SKELETON_COUNT = 10
let SEARCH_TRENDING_LIST_BOTTOM_EXTRA_DP: Float = 24
let SEARCH_TRENDING_ROW_HORIZONTAL_PADDING_DP: Float = 18
let SEARCH_TRENDING_ROW_VERTICAL_PADDING_DP: Float = 18
let SEARCH_TRENDING_RANK_TITLE_GAP_DP: Float = 18
let SEARCH_TRENDING_TITLE_TRAILING_GAP_DP: Float = 8
let SEARCH_TRENDING_RIGHT_SLOT_WIDTH_DP: Float = 28
let SEARCH_TRENDING_ICON_WIDTH_DP: Float = 24
let SEARCH_TRENDING_ICON_HEIGHT_DP: Float = 18
let SEARCH_TRENDING_DIVIDER_START_PADDING_DP: Float = 78
let SEARCH_TRENDING_DIVIDER_ALPHA: Float = 0.35
let SEARCH_TRENDING_TITLE_RESOURCE = "w8h_search_trending_title"
let SEARCH_TRENDING_ERROR_RESOURCE = "w8h_search_trending_err"
let SEARCH_TRENDING_BACK_RESOURCE = "w8h_back"
let SEARCH_TRENDING_REFRESH_RESOURCE = "w8h_refresh"
let SEARCH_TRENDING_LIVE_BADGE_RESOURCE = "w8h_live_streaming_badge"

func resolveSearchTrendingBlurReadySpec(isLoading: Bool) -> Bool {
    !isLoading
}

func shouldShowSearchTrendingSkeletonSpec(isLoading: Bool) -> Bool {
    isLoading
}

func shouldShowSearchTrendingErrorBoxSpec(error: String?, itemCount: Int, isLoading: Bool) -> Bool {
    !isLoading && error != nil && itemCount == 0
}

func resolveSearchTrendingRightSlotKindSpec(hasIconUrl: Bool, showLiveBadge: Bool, subtitleNonBlank: Bool) -> String {
    if hasIconUrl { return "icon" }
    if showLiveBadge { return "liveBadge" }
    if subtitleNonBlank { return "subtitle" }
    return "none"
}

func resolveSearchTrendingListingTopPaddingSpec(scaffoldTop: Float) -> Float {
    scaffoldTop
}

func resolveSearchTrendingListingBottomPaddingSpec(scaffoldBottom: Float) -> Float {
    scaffoldBottom + SEARCH_TRENDING_LIST_BOTTOM_EXTRA_DP
}

func resolveSearchTrendingKeywordRenderKeysSpec(keywords: [String]) -> [String] {
    var seen: [String: Int] = [:]
    return keywords.map { kw in
        let n = (seen[kw] ?? 0) + 1
        seen[kw] = n
        return n == 1 ? kw : "\(kw)#\(n)"
    }
}

func resolveSearchTrendingKeywordItemKeySpec(renderKey: String) -> String {
    "keyword_\(renderKey)"
}