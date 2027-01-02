import Foundation

/// 上游 search/TopicDetailScreen.kt 的 Swift 对照：话题详情页（话题顶栏/头图使用 normalizeSearchImageUrl 与 PageAwareAsyncImage；列表使用 DynamicCardV2 配 DynamicCardActions/DynamicCardInteractionActions/DynamicCardNavigationActions；顶部用 TopicTopDetails；含动态发布入口 DynamicPublishComposer 与 DynamicPublishTopic、内容切换用 DynamicAdaptiveSegmentedControl；骨架用 DynamicFeedSkeletonCard 与 ContentSkeletonBlock + rememberStaticSkeletonBlockColor；列表项带异步列表动效（asyncListItemMotion/rememberAsyncListMotionPhase）与弹性按压（appElasticPress）；底部内侧间距用 resolveBottomSafeAreaPadding 叠加导航栏；玻璃形态与液态 dock 联动（rememberAppChromeLiquidGlassEnabled 与 BottomBarMatchedReusableLiquidDock、resolveFloatingDockGeometryScale）；顶部与内容宽用 responsiveContentWidth；主题用 LocalAppUiStyle 判定 Miuix；支持 Miuix 按钮）。
let TOPIC_DETAIL_HERO_ASPECT_RATIO: Float = 16.0 / 9.0
let TOPIC_DETAIL_DEFAULT_PAGE_SIZE = 20

struct TopicDetailStateSpec: Equatable {
    var topicId: String = ""
    var hasTopDetails: Bool = false
    var itemCount: Int = 0
    var isLoading: Bool = false
    var error: String? = nil
    var hasMore: Bool = false
}

func shouldShowTopicDetailSkeletonSpec(isLoading: Bool, itemCount: Int) -> Bool {
    isLoading && itemCount == 0
}

func shouldShowTopicDetailErrorSpec(error: String?, itemCount: Int) -> Bool {
    error != nil && itemCount == 0
}

func resolveTopicDetailBodyKindSpec(isLoading: Bool, itemCount: Int, hasError: Bool) -> String {
    if isLoading && itemCount == 0 { return "skeleton" }
    if hasError && itemCount == 0 { return "error" }
    if itemCount == 0 { return "empty" }
    return "list"
}

func shouldLoadMoreTopicItemsSpec(hasMore: Bool, isLoading: Bool) -> Bool {
    hasMore && !isLoading
}

func resolveTopicDetailHeaderImageSpec(rawUrl: String) -> String {
    rawUrl.trimmingCharacters(in: .whitespaces).isEmpty ? "" : rawUrl
}

func resolveTopicDetailBottomPaddingSpec(navigationBottom: Float, extra: Float = 0) -> Float {
    navigationBottom + extra
}

func shouldUseTopicDetailAsyncMotionSpec(itemCount: Int) -> Bool {
    itemCount > 0
}

func shouldShowTopicComposerBarSpec(isDetail: Bool) -> Bool {
    isDetail
}

func resolveTopicDetailTabKeysSpec() -> [String] {
    ["ALL", "HOT"]
}

func shouldUseTopicDetailLiquidDockSpec(liquidGlassEnabled: Bool) -> Bool {
    liquidGlassEnabled
}

func resolveTopicDetailMiuixCheckSpec(uiStyle: String) -> Bool {
    uiStyle == "MIUIX"
}

func resolveTopicDetailCardKindSpec(hasQuiz: Bool) -> String {
    hasQuiz ? "interactive" : "standard"
}

func resolveTopicDetailFollowActionSpec(isFollowing: Bool) -> String {
    isFollowing ? "unfollow" : "follow"
}

func shouldShowTopicDetailFollowButtonSpec(hasTopicId: Bool) -> Bool {
    hasTopicId
}

func resolveTopicDetailViewCountLabelSpec(views: Int64, formatted: String) -> String {
    views > 0 ? formatted : ""
}

func resolveTopicDetailKeySpec(topicId: String, itemId: String) -> String {
    "\(topicId):\(itemId)"
}

func shouldResetTopicDetailOnTopicChangeSpec(topicChanged: Bool) -> Bool {
    topicChanged
}

func shouldApplyTopicDetailResponsiveWidthSpec(isTablet: Bool) -> Bool {
    isTablet
}

func shouldKeepTopicDetailDockVisibleSpec(showComposer: Bool) -> Bool {
    showComposer
}

func shouldForwardTopicDetailUserClickSpec(uid: Int64) -> Bool {
    uid > 0
}

func shouldOpenTopicDetailTopicSpec(topicId: String) -> Bool {
    !topicId.isEmpty
}

func resolveTopicDetailSelectedTabIndexSpec(key: String) -> Int {
    key == "HOT" ? 1 : 0
}

func shouldRequestTopicDetailRefreshSpec(userRefresh: Bool) -> Bool {
    userRefresh
}

func shouldCollapseTopicDetailHeroOnScrollSpec(scrollPx: Float) -> Bool {
    scrollPx > 0
}

func resolveTopicDetailActionsCountSpec() -> Int {
    3
}

func shouldShowTopicDetailPublishFabSpec(canPublish: Bool) -> Bool {
    canPublish
}