import Foundation

/// 上游 bangumi/BangumiReviewScreen.kt 的 Swift 对照：番剧长评/短评页（参数 mediaId/title 与返回、打开外链、打开文章、embedded 默认 false、contentActive 默认 true、用户点击回调；评论类型固定 LONG/SHORT 两类且各有独立列表状态与表头折叠进度；按 mediaId 记录各类型排序值；缓存项含 items/nextCursor/hasMore/count；排序切换与加载更多用 cursor 分页，排序值 0 起；状态变化时按列表滚动折叠表头（headerHeight 与 collapse 比例），支持滚动到顶部、拖拽手势与嵌套滚动拦截；深浅主题区分（isAppInDarkTheme）；提示用 bulletinController 或 AppStatusPill；未登录/加载失败走 toUserFriendlyMessage 文案；空态与骨架分类型渲染，条目含星级、作者、时间与精选标签）。
let BANGUMI_REVIEW_TYPES: [String] = ["LONG", "SHORT"]
let BANGUMI_REVIEW_DEFAULT_TYPE = "LONG"
let BANGUMI_REVIEW_DEFAULT_SORT = 0

struct BangumiReviewCachedSpec: Equatable {
    var itemCount: Int = 0
    var nextCursor: String = ""
    var hasMore: Bool = false
    var count: Int? = nil
}

func resolveBangumiReviewInitialTypeSpec() -> String {
    BANGUMI_REVIEW_DEFAULT_TYPE
}

func resolveBangumiReviewTypeKeysSpec() -> [String] {
    BANGUMI_REVIEW_TYPES
}

func resolveBangumiReviewListStateKeySpec(reviewType: String) -> String {
    reviewType == "SHORT" ? "shortList" : "longList"
}

func resolveBangumiReviewHeaderCollapseKeySpec(reviewType: String) -> String {
    reviewType == "SHORT" ? "shortHeaderCollapse" : "longHeaderCollapse"
}

func resolveBangumiReviewHeaderCollapseFractionSpec(scrollOffsetPx: Int, headerHeightPx: Int) -> Float {
    guard headerHeightPx > 0 else { return 0 }
    return min(max(Float(scrollOffsetPx) / Float(headerHeightPx), 0), 1)
}

func shouldLoadMoreBangumiReviewsSpec(hasMore: Bool, isLoading: Bool, nextCursor: String) -> Bool {
    hasMore && !isLoading && !nextCursor.isEmpty
}

func resolveBangumiReviewSortOptionsSpec() -> [Int] {
    [0, 1, 2]
}

func resolveBangumiReviewLoadMoreCursorSpec(nextCursor: String, previousCursor: String) -> (cursor: String, reachedEnd: Bool) {
    (nextCursor, nextCursor.isEmpty || nextCursor == previousCursor)
}

func shouldShowBangumiReviewEmptySpec(itemCount: Int, isLoading: Bool) -> Bool {
    itemCount == 0 && !isLoading
}

func shouldShowBangumiReviewErrorSpec(error: String?, itemCount: Int) -> Bool {
    error != nil && itemCount == 0
}

func shouldCacheBangumiReviewsSpec(isEmbedded: Bool) -> Bool {
    !isEmbedded
}

func shouldSkipBangumiReviewLoadSpec(contentActive: Bool) -> Bool {
    !contentActive
}

func resolveBangumiReviewLoadKeySpec(mediaId: Int64, reviewType: String, sort: Int) -> String {
    "\(mediaId)|\(reviewType)|\(sort)"
}

func shouldResetBangumiReviewOnMediaChangeSpec(mediaChanged: Bool) -> Bool {
    mediaChanged
}

func shouldShowBangumiReviewSortMenuSpec(itemCount: Int) -> Bool {
    itemCount > 0
}

func resolveBangumiReviewCountTextSpec(count: Int?, formatted: String) -> String {
    count == nil ? "" : formatted
}

func shouldHandleBangumiReviewBackSpec() -> Bool {
    true
}

func shouldUseBangumiReviewNestedScrollCollapseSpec() -> Bool {
    true
}

func shouldShowBangumiReviewLoadingFooterSpec(isLoadingMore: Bool) -> Bool {
    isLoadingMore
}

func resolveBangumiReviewStarThresholdSpec(rating: Float) -> Int {
    Int(max(min(rating, 10), 0) / 2)
}

func shouldOpenBangumiReviewArticleSpec(length: Int) -> Bool {
    length > 0
}

func resolveBangumiReviewErrorFallbackResourceSpec() -> String {
    "w15_load_failed"
}

func shouldRefreshBangumiReviewOnContentActiveSpec(contentActive: Bool, wasInactive: Bool) -> Bool {
    contentActive && wasInactive
}

func shouldShowBangumiReviewTitleSpec(title: String) -> Bool {
    !title.trimmingCharacters(in: .whitespaces).isEmpty
}

func shouldUseBangumiReviewDarkPaletteSpec(isDark: Bool) -> Bool {
    isDark
}