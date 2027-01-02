import Foundation

/// 上游 dynamic/DynamicDetailScreen.kt 的 Swift 对照：动态详情页（承载 DynamicItem 与评论互动（rememberDynamicCommentLikeAction）；支持评论线程导航模糊（commentThreadNavigationBlur）与 AppSplitLayout 分栏；顶栏含返回/布局切换（AppGridLayoutIcon / AppListLayoutIcon）；列表用 AppLazyColumn、rememberLazyListState 与 snapshotFlow 滚动驱动；卡片使用 DynamicCardV2 配 DynamicCardActions / InteractionActions / NavigationActions；图片点击进入预览（Rect 锚点与 coil imageLoader）；评论输入与回复弹层含 AppTextField、AppRadioButton、AppAlertDialog 与 AppDialogAction；删除动态动作 DynamicDeleteAction；举报/屏蔽等菜单；转发弹层与点赞/收藏；HomeSettings 相关动态页签布局与可见 ID 默认 defaultDynamicTabVisibleIds；错误用 ListLoadError；响应宽 responsiveContentWidth；浅色/深色配色以 MaterialTheme.colorScheme 派生）。
let DYNAMIC_DETAIL_COMMENT_PAGE_SIZE = 20
let DYNAMIC_DETAIL_MAX_IMAGE_PREVIEW_COUNT = 9

struct DynamicDetailStateSpec: Equatable {
    var itemPresent: Bool = false
    var commentCount: Int = 0
    var isLoading: Bool = false
    var error: String? = nil
    var isReplying: Bool = false
    var replyText: String = ""
    var selectedImageIndex: Int? = nil
}

func resolveDynamicDetailLayoutKindSpec(isSplitLayout: Bool) -> String {
    isSplitLayout ? "SPLIT" : "SINGLE"
}

func shouldShowDynamicDetailCommentBlurSpec(showComments: Bool, progress: Float) -> Bool {
    showComments && progress > 0
}

func shouldLoadMoreDynamicDetailCommentsSpec(hasMore: Bool, isLoading: Bool) -> Bool {
    hasMore && !isLoading
}

func resolveDynamicDetailDeleteActionSpec(deleted: Bool) -> String {
    deleted ? "dismiss" : "keepWithError"
}

func shouldOpenDynamicDetailImagePreviewSpec(hasImages: Bool, index: Int) -> Bool {
    hasImages && index >= 0
}

func resolveDynamicDetailCommentCountSpec(base: Int, added: Int, deleted: Int) -> Int {
    max(base + added - deleted, 0)
}

func shouldConfirmDynamicDetailReplySpec(text: String, isSending: Bool) -> Bool {
    !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSending
}

func resolveDynamicDetailRouteKeySpec(dynamicId: String) -> String {
    "dynamic_detail_\(dynamicId)"
}

func shouldShowDynamicDetailSkeletonSpec(isLoading: Bool, hasItem: Bool) -> Bool {
    isLoading && !hasItem
}

func shouldShowDynamicDetailErrorSpec(hasError: Bool, hasItem: Bool) -> Bool {
    hasError && !hasItem
}

func resolveDynamicDetailContentMaxWidthSpec() -> String {
    "responsiveContentWidth"
}

func shouldUseDynamicDetailAdaptiveLayoutSpec(isTablet: Bool) -> Bool {
    isTablet
}

func resolveDynamicDetailVisibleTabIdsSpec(current: [String], toggled: String) -> [String] {
    current.contains(toggled) ? current.filter { $0 != toggled } : current + [toggled]
}

func shouldDismissDynamicDetailMenuOnActionSpec() -> Bool {
    true
}

func shouldCaptureDynamicDetailScrollForCollapseSpec() -> Bool {
    true
}

func resolveDynamicDetailExitTransitionKindSpec(reduceMotion: Bool) -> String {
    reduceMotion ? "fadeOut" : "fadeOut+slideOutHorizontally"
}

func shouldShowDynamicDetailCopyActionSpec() -> Bool {
    true
}

func shouldEnableDynamicDetailShareSpec(hasItem: Bool) -> Bool {
    hasItem
}

func resolveDynamicDetailCommentSortKeySpec(sortKey: String) -> String {
    sortKey.isEmpty ? "HOT" : sortKey
}

func shouldInterceptDynamicDetailBackOnMenuSpec(menuOpen: Bool) -> Bool {
    menuOpen
}

func shouldShowDynamicDetailImageBadgeSpec(imageCount: Int) -> Bool {
    imageCount > 1
}

func resolveDynamicDetailRefreshKeySpec(dynamicId: String, revision: Int) -> String {
    "\(dynamicId):\(revision)"
}

func shouldKeepDynamicDetailDraftOnRefreshSpec() -> Bool {
    true
}

func resolveDynamicDetailToolbarActionsSpec(isOwn: Bool) -> [String] {
    isOwn ? ["edit", "delete"] : ["report", "hide"]
}

func shouldShowDynamicDetailForwardSheetSpec(forwardClicked: Bool, hasItem: Bool) -> Bool {
    forwardClicked && hasItem
}

func resolveDynamicDetailLikeToggleSpec(current: Bool) -> Bool {
    !current
}

func shouldLoadDynamicDetailOnEnterSpec(dynamicId: String) -> Bool {
    !dynamicId.isEmpty
}

func shouldUseDynamicDetailSplitPaneSpec(isTablet: Bool, isLandscape: Bool) -> Bool {
    isTablet && isLandscape
}

func shouldShowDynamicDetailCommentInputSpec(isLoggedIn: Bool) -> Bool {
    isLoggedIn
}
func shouldResetDynamicDetailStateOnIdChangeSpec(idChanged: Bool) -> Bool {
    idChanged
}
func shouldAnimateDynamicDetailEnterSpec() -> Bool {
    true
}
func shouldPreserveDynamicDetailCommentsOnLikeSpec() -> Bool {
    true
}
func resolveDynamicDetailPanelHeightFractionSpec(isTablet: Bool) -> Float {
    isTablet ? 0.6 : 0.8
}
func shouldUseDynamicDetailStandaloneScaffoldSpec(isEmbedded: Bool) -> Bool {
    !isEmbedded
}
func shouldDismissDynamicDetailOnDeleteSuccessSpec(deleted: Bool) -> Bool {
    deleted
}
func shouldHandleDynamicDetailDeepLinkSpec() -> Bool {
    true
}
func shouldShowDynamicDetailVoteCardSpec() -> Bool {
    true
}
func shouldTrackDynamicDetailScrollPositionSpec() -> Bool {
    true
}
func resolveDynamicDetailSelectedTabIndexSpec() -> Int {
    0
}
func shouldUseDynamicDetailCompactCardSpec() -> Bool {
    false
}
func shouldPreloadDynamicDetailImagesSpec() -> Bool {
    true
}
func shouldConfirmDynamicDetailDeleteSpec() -> Bool {
    true
}
func resolveDynamicDetailReplyTargetSpec(commentId: String?) -> String? {
    commentId
}
func shouldCloseDynamicDetailReplyAfterSendSpec(sent: Bool) -> Bool {
    sent
}
func shouldUseDynamicDetailGlassMenuSpec() -> Bool {
    true
}
func shouldShowDynamicDetailLoadingMoreSpec(isLoadingMore: Bool) -> Bool {
    isLoadingMore
}
func shouldKeepDynamicDetailImagePreviewStateSpec() -> Bool {
    true
}
func shouldEmitDynamicDetailErrorPillSpec(hasError: Bool) -> Bool {
    hasError
}
func shouldUseDynamicDetailAdaptiveTopBarSpec() -> Bool {
    true
}
func shouldHandleDynamicDetailMenuBackSpec() -> Bool {
    true
}
func shouldShowDynamicDetailEmptySpec(hasItem: Bool, isLoading: Bool) -> Bool {
    !hasItem && !isLoading
}
func shouldResetDynamicDetailDraftOnSendFailureSpec() -> Bool {
    false
}