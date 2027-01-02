import Foundation

/// 上游 video/ui/components/UpPreviewSheet.kt 的 Swift 对照：UP 主预览弹层（使用 PageAwareAsyncImage 与 Head 按钮；关注操作走 rememberFollowActionWithConfirmation 需二次确认；采用带底部安全区的弹层内容、底部 sheet 动效 rememberAppBottomSheetMotion；网格使用 AppLazyVerticalGrid 与 GridCells、GridItemSpan 跨行、itemsIndexed 与 rememberLazyGridState；支持预测性返回处理 AppDialogPredictiveBackHandler 与 AppDialogBackState；嵌套滚动联动表头折叠（NestedScrollConnection 拦截向上滚动并限制速度）；图片评分、视频列表卡片使用 videoCardTitleMaxLines/Overflow 与 resolveIndexedVideoLazyKey；条目相关接口属于 WbiUtils 签名网络请求，订阅动态含 feed 徽标 FeedVideoStatusBadges；关注按钮在已关注/未关注切换显示文案）。
let UP_PREVIEW_SHEET_GRID_SPAN_FULL = 1
let UP_PREVIEW_SHEET_NESTED_SCROLL_CONSUME_LIMIT: Float = 0

func shouldConfirmFollowActionSpec(requiresConfirmation: Bool) -> Bool {
    requiresConfirmation
}

func resolveUpPreviewGridKeySpec(index: Int, bvid: String) -> String {
    "\(index):\(bvid)"
}

func shouldHandleUpPreviewPredictiveBackSpec() -> Bool {
    true
}

func resolveUpPreviewHeaderCollapseSpec(scrollDelta: Float, currentCollapse: Float, maxHeaderPx: Float) -> Float {
    guard maxHeaderPx > 0 else { return 0 }
    let next = currentCollapse + scrollDelta
    return min(max(next, 0), maxHeaderPx)
}

func shouldInterceptUpPreviewNestedScrollSpec(source: String, delta: Float) -> Bool {
    source == "DRAG" && delta < 0
}

func resolveUpPreviewFollowButtonKindSpec(isFollowing: Bool) -> String {
    isFollowing ? "unfollow" : "follow"
}

func shouldShowUpPreviewLoadingSpec(isLoading: Bool, itemCount: Int) -> Bool {
    isLoading && itemCount == 0
}

func shouldShowUpPreviewErrorSpec(error: String?, itemCount: Int) -> Bool {
    error != nil && itemCount == 0
}

func shouldLoadMoreUpPreviewSpec(hasMore: Bool, isLoading: Bool) -> Bool {
    hasMore && !isLoading
}

func resolveUpPreviewTitleMaxLinesSpec() -> Int {
    2
}

func shouldShowUpPreviewBadgeSpec(hasBadge: Bool) -> Bool {
    hasBadge
}

func shouldUseUpPreviewReversedScrollSpec() -> Bool {
    false
}

func resolveUpPreviewFallbackNameSpec(name: String) -> String {
    name.trimmingCharacters(in: .whitespaces).isEmpty ? "UP" : name
}

func shouldEnableUpPreviewPrimaryActionSpec(hasMid: Bool) -> Bool {
    hasMid
}

func shouldShowUpPreviewFollowerCountSpec(count: Int64) -> Bool {
    count >= 0
}

func resolveUpPreviewBottomPaddingSpec(navigationBottom: Float, extra: Float) -> Float {
    navigationBottom + extra
}

func shouldUseUpPreviewSheetMotionSpec() -> Bool {
    true
}

func shouldRequestUpPreviewFollowStateSpec(isLoggedIn: Bool) -> Bool {
    isLoggedIn
}

func shouldDismissUpPreviewOnBackSpec() -> Bool {
    true
}

func resolveUpPreviewItemCountSpec(count: Int) -> Int {
    max(count, 0)
}

func shouldShowUpPreviewEmptySpec(itemCount: Int, isLoading: Bool, hasError: Bool) -> Bool {
    itemCount == 0 && !isLoading && !hasError
}

func shouldUseUpPreviewGlassSurfaceSpec(glassEnabled: Bool) -> Bool {
    glassEnabled
}

func shouldKeepUpPreviewStateAcrossPagesSpec() -> Bool {
    true
}

func shouldShowUpPreviewSearchEntrySpec(hasSearch: Bool) -> Bool {
    hasSearch
}

func resolveUpPreviewTimeoutMsSpec() -> Int {
    15000
}

func shouldCombineUpPreviewRequestsSpec() -> Bool {
    true
}

func shouldShowUpPreviewBannerSpec(hasBanner: Bool) -> Bool {
    hasBanner
}

func shouldUseUpPreviewCompactHeaderSpec(isTablet: Bool) -> Bool {
    isTablet
}

func shouldAllowUpPreviewRefreshSpec() -> Bool {
    true
}