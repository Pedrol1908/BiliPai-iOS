import Foundation

/// 上游 article/ArticleDetailScreen.kt 的 Swift 对照：专栏详情页（阅读正文使用 SelectionContainer 可选文本与 AppLazyColumn 段落渲染，块级内容含图片/分割线/代码/投票/链接卡；支持正文图片预览并记录锚点 Rect；评论输入坞用 rememberCommentDockBackdrop 与 rememberCommentDockVisibilityState 控制可见性与背景；顶部滚动兼容 StatusBarScrollableContent 与 sharedGlobalWallpaperBackground；标题栏折叠与顶栏玻璃用 hazeSourceCompat 与 nestedScroll；skeleton 使用 ArticleDetailSkeleton；标题与正文文字样式支持 LineBreak/Hyphens 与首行缩进；带 BackHandler 拦截返回；文章阅读存储 ArticleReadingStore 关联字体与进度；数据宽限 AppContentWidthTokens；文章合集导航与上/下篇；占位与加载错误重试；支持硬币/收藏/点赞/分享与转发；视频卡与动态卡引用；AIGC 摘要弹层与目录跳转）。
let ARTICLE_DETAIL_DEFAULT_TEXT_SCALE: Float = 1.0
let ARTICLE_DETAIL_DEFAULT_LINE_HEIGHT_MULTIPLIER: Float = 1.6

struct ArticleDetailUiStateSpec: Equatable {
    var articleId: String = ""
    var isLoading: Bool = false
    var hasContent: Bool = false
    var error: String? = nil
    var blockCount: Int = 0
    var activeBlockIndex: Int = 0
    var showComments: Bool = false
    var previewImageIndex: Int? = nil
}

func resolveArticleDetailBodyKindSpec(isLoading: Bool, hasContent: Bool, hasError: Bool) -> String {
    if isLoading && !hasContent { return "skeleton" }
    if hasError && !hasContent { return "error" }
    if !hasContent { return "empty" }
    return "content"
}

func resolveArticleDetailTextScaleSpec(savedScale: Float?) -> Float {
    guard let s = savedScale, s > 0 else { return ARTICLE_DETAIL_DEFAULT_TEXT_SCALE }
    return min(max(s, 0.8), 1.6)
}

func shouldShowArticleDetailCommentsSpec(showComments: Bool) -> Bool {
    showComments
}

func resolveArticleDetailActiveBlockKeySpec(blockId: String, index: Int) -> String {
    blockId.isEmpty ? "block_\(index)" : blockId
}

func shouldJumpArticleDetailToBlockSpec(targetIndex: Int, currentIndex: Int) -> Bool {
    targetIndex != currentIndex && targetIndex >= 0
}

func shouldOpenArticleDetailImagePreviewSpec(index: Int) -> Bool {
    index >= 0
}

func resolveArticleDetailReadingPositionSpec(blockIndex: Int, offset: Int) -> String {
    "\(blockIndex):\(offset)"
}

func shouldRestoreArticleDetailPositionSpec(savedKey: String, blockCount: Int) -> Bool {
    !savedKey.isEmpty && blockCount > 0
}

func resolveArticleDetailBottomBarVisibilitySpec(dockVisible: Bool, showComments: Bool) -> Bool {
    !showComments
}

func shouldShowArticleDetailCommentDockSpec(hasComments: Bool) -> Bool {
    hasComments
}

func resolveArticleDetailTopBarAlphaSpec(scrollOffsetPx: Float, fadeRangePx: Float) -> Float {
    guard fadeRangePx > 0 else { return 1 }
    return min(max(scrollOffsetPx / fadeRangePx, 0), 1)
}

func shouldShowArticleDetailOutlineSpec(blockCount: Int) -> Bool {
    blockCount > 3
}

func resolveArticleDetailWidthModeSpec(isTablet: Bool) -> String {
    isTablet ? "wide" : "single"
}

func shouldPreserveArticleDetailReadingOnBackSpec() -> Bool {
    true
}

func resolveArticleDetailFontFamilySpec(preferred: String) -> String {
    preferred.isEmpty ? "serif" : preferred
}

func shouldInterceptArticleDetailBackOnCommentsSpec(showComments: Bool) -> Bool {
    showComments
}

func resolveArticleDetailRelatedArticlesCountSpec(count: Int) -> Int {
    max(count, 0)
}

func shouldShowArticleDetailVoteBlockSpec(isVote: Bool) -> Bool {
    isVote
}

func shouldShowArticleDetailCodeBlockSpec(isCode: Bool) -> Bool {
    isCode
}

func resolveArticleDetailLineHeightSpec(fontSizeSp: Float, multiplier: Float = ARTICLE_DETAIL_DEFAULT_LINE_HEIGHT_MULTIPLIER) -> Float {
    fontSizeSp * multiplier
}

func shouldRequestArticleDetailAigcSummarySpec(hasSummary: Bool, available: Bool) -> Bool {
    available
}

func shouldShowArticleDetailErrorRetrySpec(hasError: Bool, hasContent: Bool) -> Bool {
    hasError && !hasContent
}

func shouldEnableArticleDetailSelectionSpec() -> Bool {
    true
}

func shouldUseArticleDetailGlobalWallpaperSpec(hasWallpaper: Bool) -> Bool {
    hasWallpaper
}

func shouldShowArticleDetailCoverSpec(coverUrl: String) -> Bool {
    !coverUrl.trimmingCharacters(in: .whitespaces).isEmpty
}

func shouldApplyArticleDetailDimFilterSpec() -> Bool {
    true
}

func resolveArticleDetailCoverAspectSpec() -> Float {
    16.0 / 9.0
}
func shouldRefreshArticleDetailOnResumeSpec() -> Bool {
    false
}
func shouldShowArticleDetailCollectionNavSpec(collectionId: Int64) -> Bool {
    collectionId > 0
}
func shouldTrackArticleDetailScrollSpec() -> Bool {
    true
}
func shouldShowArticleDetailSkeletonBlocksSpec(count: Int) -> Int {
    min(max(count, 1), 12)
}
func shouldAnimateArticleDetailEnterSpec(reduceMotion: Bool) -> Bool {
    !reduceMotion
}
func shouldShowArticleDetailTopBarSpec() -> Bool {
    true
}
func shouldOpenArticleDetailLinkExternallySpec(hasHandler: Bool) -> Bool {
    hasHandler
}
func shouldResetArticleDetailOnIdChangeSpec(idChanged: Bool) -> Bool {
    idChanged
}
func shouldShowArticleDetailLikeAnimateSpec(liked: Bool) -> Bool {
    liked
}
func shouldKeepArticleDetailStateAcrossRotationSpec() -> Bool {
    true
}
func shouldShowArticleDetailForwardSpec() -> Bool {
    true
}
func shouldUseArticleDetailPinnedTopBarSpec() -> Bool {
    true
}
func shouldDismissArticleDetailCommentsOnBackSpec() -> Bool {
    true
}
func shouldShowArticleDetailCommentCountSpec(count: Int) -> Bool {
    count >= 0
}
func shouldEmitArticleDetailToastSpec(messageNonEmpty: Bool) -> Bool {
    messageNonEmpty
}
func shouldShowArticleDetailFloatingActionsSpec() -> Bool {
    true
}
func shouldLoadArticleDetailCommentsLazilySpec(showComments: Bool) -> Bool {
    showComments
}
func shouldPersistArticleDetailProgressSpec() -> Bool {
    true
}
func shouldShowArticleDetailBottomSheetSpec() -> Bool {
    false
}
func shouldHandleArticleDetailDeepLinkSpec() -> Bool {
    true
}
func shouldUseArticleDetailAdaptiveWidthSpec() -> Bool {
    true
}
func shouldRenderArticleDetailBlocksSpec() -> Bool {
    true
}
func resolveArticleDetailRouteKeySpec(articleId: String) -> String {
    "article_detail_\(articleId)"
}
func shouldShowArticleDetailRefreshIndicatorSpec() -> Bool {
    false
}
func shouldClearArticleDetailErrorOnRetrySpec() -> Bool {
    true
}
func shouldUseArticleDetailReadingStoreSpec() -> Bool {
    true
}
func shouldShowArticleDetailAuthorCardSpec(hasAuthor: Bool) -> Bool {
    hasAuthor
}
func shouldTrackArticleDetailPositionSpec() -> Bool {
    true
}
func shouldPreventArticleDetailDoubleBackSpec() -> Bool {
    true
}
func shouldShowArticleDetailOutlineSheetSpec(showOutline: Bool) -> Bool {
    showOutline
}
func resolveArticleDetailMaxWidthDpSpec() -> Float {
    720
}
func shouldUseArticleDetailFullBleedImagesSpec() -> Bool {
    true
}
func shouldAnimateArticleDetailCommentDockSpec() -> Bool {
    true
}
func resolveArticleDetailCommentDockHeightDpSpec() -> Float {
    56
}
func shouldApplyArticleDetailReadingFontSpec() -> Bool {
    true
}
func shouldShowArticleDetailAudioEntrySpec(hasAudio: Bool) -> Bool {
    hasAudio
}
func shouldUseArticleDetailOutlineSheetPolicySpec() -> Bool {
    true
}
func shouldShowArticleDetailTopShareSpec() -> Bool {
    true
}
func shouldRefreshArticleDetailCommentsSpec(commentsChanged: Bool) -> Bool {
    commentsChanged
}
func shouldCollapseArticleDetailOutlineSpec() -> Bool {
    true
}
func shouldUseArticleDetailGlassDockSpec(liquidGlassEnabled: Bool) -> Bool {
    liquidGlassEnabled
}
func shouldShowArticleDetailReadingProgressSpec() -> Bool {
    true
}
func shouldMarkArticleDetailReadSpec() -> Bool {
    true
}
func shouldDismissArticleDetailOnBackSpec() -> Bool {
    true
}
func resolveArticleDetailScrollTargetSpec() -> String {
    "blockIndex"
}
func shouldShowArticleDetailSelectionMenuSpec() -> Bool {
    true
}
func shouldUseArticleDetailSkeletonSpec() -> Bool {
    true
}