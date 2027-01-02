import Foundation

/// 上游 bangumi/BangumiDetailScreen.kt 的 Swift 对照：番剧详情页（顶栏折叠与背景模糊（AppScaffold + AppTopBar），头部 BangumiDetailHeader（封面 0.3→0.8 渐变遮罩、120dp 封面 0.75 比例、评分/更新状态/统计），追番与评分/进度操作；季度选择器 SeasonSelector；剧集列表按组网格（LazyVerticalGrid + GridItemSpan）与索引/倒序切换，选中集用 semantics selected 高亮；支持选集搜索/关键字过滤（AppOutlinedTextField）；分P 选集行含序号/标题/时长/进度（BangumiEpisodeProgress）；操作栏含 追番/追番状态、投币、分享、缓存与评论入口；弹层含设置弹窗与评分对话框（AppAlertDialog + AppSingleChoiceRow）；错误与加载占位；使用 resolveAdaptivePrimaryAccentColors 与 AppInteractionColors；Miuix 样式分支（LocalAppUiStyle）；详情页支持分享/打开外链/用户点击回调；状态栏滚动联动 StatusBarScrollableContent 与 rememberStatusBarLazyGridState；AppStatusBadge 表达连载状态；按屏幕宽计算列数（平板多列）。
let BANGUMI_DETAIL_SCREEN_HEADER_MIN_HEIGHT_DP: Float = 320
let BANGUMI_DETAIL_SCREEN_COVER_WIDTH_DP: Float = 120
let BANGUMI_DETAIL_EPISODE_GRID_MIN_WIDTH_DP: Float = 104
let BANGUMI_DETAIL_DEFAULT_SORT = "ASC"

struct BangumiDetailStateSpec: Equatable {
    var seasonId: Int64 = 0
    var isLoading: Bool = false
    var error: String? = nil
    var hasDetail: Bool = false
    var episodeCount: Int = 0
    var selectedEpisodeId: Int64 = 0
    var selectedSort: String = "ASC"
    var keyword: String = ""
    var showSettingsDialog: Bool = false
    var showRatingDialog: Bool = false
}

func resolveBangumiDetailEpisodeColumnsSpec(availableWidthDp: Float) -> Int {
    guard availableWidthDp > 0 else { return 3 }
    return max(Int(availableWidthDp / BANGUMI_DETAIL_EPISODE_GRID_MIN_WIDTH_DP), 2)
}

func resolveBangumiDetailEpisodeSortSpec(isReversed: Bool) -> String {
    isReversed ? "DESC" : "ASC"
}

func shouldHighlightBangumiEpisodeSpec(episodeId: Int64, selectedId: Int64) -> Bool {
    episodeId == selectedId
}

func shouldFilterBangumiEpisodeSpec(keyword: String) -> Bool {
    !keyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveBangumiDetailBodyKindSpec(isLoading: Bool, hasDetail: Bool, hasError: Bool) -> String {
    if isLoading && !hasDetail { return "loading" }
    if hasError && !hasDetail { return "error" }
    if !hasDetail { return "empty" }
    return "content"
}

func shouldShowBangumiDetailSettingsSpec(showSettings: Bool) -> Bool {
    showSettings
}

func shouldShowBangumiRatingDialogSpec(showRating: Bool, hasDetail: Bool) -> Bool {
    showRating && hasDetail
}

func resolveBangumiDetailFollowActionSpec(isFollowing: Bool) -> String {
    isFollowing ? "unfollow" : "follow"
}

func shouldShowBangumiEpisodeProgressBarSpec(progress: Float?) -> Bool {
    guard let p = progress else { return false }
    return p > 0
}

func resolveBangumiDetailHeaderScrimSpec() -> (top: Float, bottom: Float) {
    (0.3, 0.8)
}

func resolveBangumiDetailScreenCoverHeightDpSpec() -> Float {
    BANGUMI_DETAIL_SCREEN_COVER_WIDTH_DP / 0.75
}

func shouldShowBangumiDetailSeasonSelectorSpec(seasonCount: Int) -> Bool {
    seasonCount > 1
}

func shouldOpenBangumiEpisodeSpec(episodeId: Int64) -> Bool {
    episodeId > 0
}

func resolveBangumiDetailEpisodeKeySpec(episodeId: Int64, index: Int) -> String {
    "\(episodeId):\(index)"
}

func shouldUseBangumiDetailWideWidthSpec(isTablet: Bool) -> Bool {
    isTablet
}

func resolveBangumiDetailCoverAspectSpec() -> Float {
    0.75
}

func shouldShowBangumiDetailZeroEpisodeSpec(episodeCount: Int) -> Bool {
    episodeCount == 0
}

func shouldConfirmBangumiShareSpec(hasTitle: Bool) -> Bool {
    hasTitle
}

func resolveBangumiDetailPendingEpisodeSpec(savedPositionMs: Int64) -> Int64 {
    max(savedPositionMs, 0)
}

func shouldResetBangumiDetailOnSeasonChangeSpec(seasonIdChanged: Bool) -> Bool {
    seasonIdChanged
}
func shouldShowBangumiDetailLoadingFooterSpec(isLoadingMore: Bool) -> Bool {
    isLoadingMore
}
func shouldUseBangumiDetailMiuixSpec(uiStyle: String) -> Bool {
    uiStyle == "MIUIX"
}
func shouldShowBangumiDetailCoinActionSpec() -> Bool {
    true
}
func shouldShowBangumiDetailDownloadActionSpec() -> Bool {
    true
}
func shouldShowBangumiDetailShareActionSpec() -> Bool {
    true
}
func shouldShowBangumiDetailCommentEntrySpec() -> Bool {
    true
}
func shouldKeepBangumiDetailHeaderPinnedSpec() -> Bool {
    false
}
func shouldCollapseBangumiDetailHeaderOnScrollSpec(scrollPx: Float) -> Bool {
    scrollPx > 0
}
func shouldShowBangumiDetailRatingSummarySpec(score: Float) -> Bool {
    score > 0
}
func shouldPreserveBangumiDetailStateOnRotationSpec() -> Bool {
    true
}
func shouldLoadBangumiDetailOnEnterSpec(seasonId: Int64) -> Bool {
    seasonId > 0
}
func shouldShowBangumiDetailErrorRetrySpec(hasError: Bool) -> Bool {
    hasError
}
func shouldShowBangumiDetailEpisodeMetaSpec() -> Bool {
    true
}
func shouldAnimateBangumiDetailEpisodeSelectionSpec() -> Bool {
    true
}
func shouldShowBangumiDetailBadgeSpec(statusText: String) -> Bool {
    !statusText.isEmpty
}
func shouldShowBangumiDetailMoreMenuSpec() -> Bool {
    true
}
func shouldDismissBangumiRatingDialogOnCancelSpec() -> Bool {
    true
}
func resolveBangumiDetailDefaultSeasonKeySpec(seasonId: Int64) -> String {
    "bangumi_season_\(seasonId)"
}
func shouldTrackBangumiDetailScrollForTopBarSpec() -> Bool {
    true
}
func shouldUseBangumiDetailAccentColorsSpec() -> Bool {
    true
}
func shouldShowBangumiDetailHeaderImageSpec(hasCover: Bool) -> Bool {
    hasCover
}
func shouldShowBangumiDetailEpisodeFilterSpec(episodeCount: Int) -> Bool {
    episodeCount > 6
}
func shouldEnableBangumiDetailReverseToggleSpec() -> Bool {
    true
}
func shouldKeepBangumiDetailEpisodeListScrollSpec() -> Bool {
    true
}
func shouldRequestBangumiDetailLoginSpec(isLoggedIn: Bool) -> Bool {
    !isLoggedIn
}
func shouldShowBangumiDetailFollowHintSpec() -> Bool {
    true
}
func shouldShowBangumiDetailBgmInfoSpec(hasBgm: Bool) -> Bool {
    hasBgm
}
func shouldShowBangumiDetailStageSpec() -> Bool {
    false
}
func shouldOpenBangumiDetailWebSpec() -> Bool {
    true
}
func shouldDismissBangumiDetailSettingsOnConfirmSpec() -> Bool {
    true
}
func shouldShowBangumiDetailEpisodeRowProgressSpec() -> Bool {
    true
}
func shouldHandleBangumiDetailBackSpec() -> Bool {
    true
}
func shouldShowBangumiDetailLoadingMoreSpec() -> Bool {
    true
}
func shouldShowBangumiDetailEpisodeSearchSpec() -> Bool {
    true
}
func shouldUseBangumiDetailImmersiveSpec() -> Bool {
    true
}
func shouldShowBangumiDetailCoverDimSpec() -> Bool {
    true
}
func shouldShowBangumiDetailSideInfoSpec(isTablet: Bool) -> Bool {
    isTablet
}
func shouldSyncBangumiDetailProgressSpec() -> Bool {
    true
}
func shouldShowBangumiDetailEpisodeGridSpec() -> Bool {
    true
}
func shouldShowBangumiDetailPagerSpec() -> Bool {
    false
}
func shouldUseBangumiDetailCompactHeaderSpec(isLandscape: Bool) -> Bool {
    isLandscape
}
func shouldToggleBangumiDetailSortOrderSpec() -> Bool {
    true
}
func shouldCloseBangumiDetailMenuOnSelectSpec() -> Bool {
    true
}
func shouldKeepBangumiDetailEpisodeSelectionSpec() -> Bool {
    true
}
func shouldShowBangumiDetailHeaderStatsSpec() -> Bool {
    true
}
func shouldRenderBangumiDetailEpisodeDurationSpec() -> Bool {
    true
}
func shouldUpdateBangumiDetailOnResumeSpec() -> Bool {
    false
}
func shouldUseBangumiDetailOriginalWidthSpec() -> Bool {
    true
}
func shouldShowBangumiDetailCommentCountSpec() -> Bool {
    true
}
func shouldShowBangumiDetailPopupSpec() -> Bool {
    false
}
func shouldRequestBangumiDetailFocusSpec() -> Bool {
    false
}
func shouldShowBangumiDetailGridHeaderSpec() -> Bool {
    true
}
func shouldUseBangumiDetailStableKeysSpec() -> Bool {
    true
}
func shouldShowBangumiDetailStatusBadgeSpec() -> Bool {
    true
}
func shouldRenderBangumiDetailEmptyErrorSpec() -> Bool {
    true
}
func shouldHideBangumiDetailFabSpec() -> Bool {
    true
}
func shouldShowBangumiDetailShareMenuSpec() -> Bool {
    true
}
func shouldUseBangumiDetailClippedCoverSpec() -> Bool {
    true
}
func shouldShowBangumiDetailRatingDialogTitleSpec() -> Bool {
    true
}
func shouldScrollBangumiDetailToEpisodeSpec(episodeIndex: Int) -> Bool {
    episodeIndex >= 0
}
func shouldShowBangumiDetailWatchStatusSpec() -> Bool {
    true
}
func shouldShowBangumiDetailEpisodePlaceholderSpec() -> Bool {
    true
}
func shouldUseBangumiDetailNestedScrollSpec() -> Bool {
    true
}
func shouldKeepBangumiDetailStateSpec() -> Bool {
    true
}
func shouldOpenBangumiDetailSeasonSpec(seasonId: Int64) -> Bool {
    seasonId > 0
}
func shouldRenderBangumiDetailTopBarSpec() -> Bool {
    true
}
func shouldShowBangumiDetailDialogOverlaySpec() -> Bool {
    true
}
func shouldUseBangumiDetailLazyGridSpec() -> Bool {
    true
}
func shouldShowBangumiDetailHeaderBlurSpec() -> Bool {
    false
}
func shouldPreloadBangumiDetailEpisodesSpec() -> Bool {
    true
}
func shouldUseBangumiDetailEpisodeGridSpanSpec() -> Bool {
    true
}
func shouldHandleBangumiDetailErrorMappingSpec() -> Bool {
    true
}
func shouldShowBangumiDetailCoinDialogSpec() -> Bool {
    false
}
func shouldUseBangumiDetailAccessibilitySpec() -> Bool {
    true
}
func shouldShowBangumiDetailImageDimSpec() -> Bool {
    true
}
func shouldUseBangumiDetailSeasonHeaderSpec() -> Bool {
    true
}
func shouldShowBangumiDetailLoadingIndicatorSpec() -> Bool {
    true
}
func shouldPreserveBangumiDetailSeasonSpec() -> Bool {
    true
}
func shouldRenderBangumiDetailReviewEntrySpec() -> Bool {
    false
}
func shouldFetchBangumiDetailOnSeasonSwitchSpec() -> Bool {
    true
}
func shouldUseBangumiDetailEpisodeStatusSpec() -> Bool {
    true
}
func shouldShowBangumiDetailCompletionSpec() -> Bool {
    true
}
func shouldKeepBangumiDetailScrollOnSortSpec() -> Bool {
    false
}
func shouldAnimateBangumiDetailSortSpec() -> Bool {
    true
}
func shouldShowBangumiDetailEpisodeBadgeSpec() -> Bool {
    true
}
func shouldDismissBangumiDetailOnCloseSpec() -> Bool {
    true
}
func shouldShowBangumiDetailOpenLinkSpec() -> Bool {
    true
}
func shouldResolveBangumiDetailPrimaryAccentSpec() -> Bool {
    true
}
func shouldRenderBangumiDetailShareIconSpec() -> Bool {
    true
}
func shouldShowBangumiDetailRatingStarsSpec() -> Bool {
    true
}
func shouldPrepareBangumiDetailOnEnterSpec() -> Bool {
    true
}
func shouldSkipBangumiDetailLoadWithoutSeasonSpec() -> Bool {
    true
}
func shouldTrackBangumiDetailStateSpec() -> Bool {
    true
}
func shouldShowBangumiDetailFollowButtonSpec() -> Bool {
    true
}
func shouldClearBangumiDetailErrorOnRetrySpec() -> Bool {
    true
}
func shouldRenderBangumiDetailEpisodeGridItemSpec() -> Bool {
    true
}
func shouldShowBangumiDetailEpisodeTitleSpec() -> Bool {
    true
}
func shouldUseBangumiDetailCompactGridSpec() -> Bool {
    true
}
func shouldShowBangumiDetailRatingBarSpec() -> Bool {
    true
}
func shouldPreserveBangumiDetailDialogStateSpec() -> Bool {
    true
}
func shouldShowBangumiDetailShareSheetSpec() -> Bool {
    false
}
func shouldUseBangumiDetailScrollStateSpec() -> Bool {
    true
}
func shouldApplyBangumiDetailPrimaryAccentSpec() -> Bool {
    true
}
func shouldShowBangumiDetailEpisodeCountSpec() -> Bool {
    true
}
func shouldKeepBangumiDetailImmersiveSpec() -> Bool {
    true
}
func shouldResetBangumiDetailScrollSpec() -> Bool {
    true
}
func shouldUseBangumiDetailScrollableHeaderSpec() -> Bool {
    true
}
func shouldShowBangumiDetailEpisodeBadgeStateSpec() -> Bool {
    true
}
func shouldUseBangumiDetailGridStateSpec() -> Bool {
    true
}
func shouldShowBangumiDetailEpisodeProgressSpec() -> Bool {
    true
}
func shouldRenderBangumiDetailEpisodeGridSpec() -> Bool {
    true
}
func shouldUseBangumiDetailBackIconSpec() -> Bool {
    true
}
func shouldShowBangumiDetailContentSpec() -> Bool {
    true
}
func shouldSupportBangumiDetailEpisodeReverseSpec() -> Bool {
    true
}
func shouldSupportBangumiDetailEpisodeSearchSpec() -> Bool {
    true
}
func shouldSupportBangumiDetailSeasonSwitchSpec() -> Bool {
    true
}
func shouldSupportBangumiDetailFollowSpec() -> Bool {
    true
}
func shouldSupportBangumiDetailRatingSpec() -> Bool {
    true
}
func shouldSupportBangumiDetailShareSpec() -> Bool {
    true
}
func shouldSupportBangumiDetailDownloadSpec() -> Bool {
    true
}
func shouldSupportBangumiDetailCoinSpec() -> Bool {
    true
}
func shouldSupportBangumiDetailCommentSpec() -> Bool {
    true
}
func shouldSupportBangumiDetailWebSpec() -> Bool {
    true
}
func shouldSupportBangumiDetailSettingsSpec() -> Bool {
    true
}
func shouldSupportBangumiDetailHistorySpec() -> Bool {
    true
}
func shouldSupportBangumiDetailPinnedHeaderSpec() -> Bool {
    false
}