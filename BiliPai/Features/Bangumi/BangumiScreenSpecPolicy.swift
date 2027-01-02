import Foundation

/// 上游 bangumi/BangumiScreen.kt 的 Swift 对照：番剧/影视频道入口（BangumiScreen 承接 onBack、onBangumiClick、可默认的回调 onBangumiEpisodeClick→onBangumiClick、initialType 默认 1、onPlayEpisode 可空、onReviewsClick、onUserClick、onOpenFavoritePgc 可空；内部包 BangumiCardTransitionHost 并透传打开季/集/播放/评论/用户；BangumiHubScreen 接收 backEnabled = hubVisible 与 initialType；频道内使用共享 ViewModel 与顶栏玻璃（水波/渐进模糊、低模糊预算停用）、搜索框、液态玻璃标签行、状态栏回顶与返回顶部按钮、导航栏返回处理、Snackbar 宿主）。
let BANGUMI_HUB_DEFAULT_INITIAL_TYPE = 1

struct BangumiScreenRouteSpec: Equatable {
    var initialType: Int = 1
    var hasPlayEpisode: Bool = false
    var hasReviews: Bool = true
    var hasOpenFavoritePgc: Bool = false
}

func resolveBangumiEpisodeClickFallbackSpec(seasonId: Int64, hasExplicitHandler: Bool) -> (seasonId: Int64, openSeasonFallback: Bool) {
    (seasonId, !hasExplicitHandler)
}

func shouldEnableBangumiBackSpec(hubVisible: Bool) -> Bool {
    hubVisible
}

func shouldUseBangumiHeaderBlurSpec(themeHeaderBlurEnabled: Bool, lowBlurBudget: Bool, renderEffectBackedSupported: Bool) -> Bool {
    themeHeaderBlurEnabled && !lowBlurBudget && renderEffectBackedSupported
}

func shouldRequestBangumiProgressiveBlurSpec(progressiveTopBlurEnabled: Bool, headerBlurEnabled: Bool, lowBlurBudget: Bool) -> Bool {
    progressiveTopBlurEnabled && !headerBlurEnabled && !lowBlurBudget
}

func resolveBangumiTopChromeRenderModeSpec(hazeActive: Bool, progressiveActive: Bool, fadeActive: Bool) -> String {
    if hazeActive { return "HAZE" }
    if progressiveActive { return "PROGRESSIVE" }
    if fadeActive { return "FADE" }
    return "SOLID"
}

func shouldUseBangumiChromeTransparentSpec(chromeActive: Bool) -> Bool {
    chromeActive
}

func resolveBangumiHubTabIndexSpec(initialType: Int) -> Int {
    max(initialType, 0)
}

func shouldShowBangumiBackToTopSpec(scrollOffsetPx: Float, thresholdPx: Float) -> Bool {
    scrollOffsetPx > thresholdPx
}

func resolveBangumiNavigationBarBottomPaddingSpec(navigationBarsBottom: Float) -> Float {
    navigationBarsBottom
}

func resolveBangumiStatusBarTopPaddingSpec(statusBarsTop: Float) -> Float {
    statusBarsTop
}

func resolveBangumiCardTransitionOpenSpec(kind: String) -> String {
    switch kind {
    case "season": return "openSeason"
    case "episode": return "openEpisode"
    case "play": return "playEpisode"
    case "review": return "openReviews"
    case "user": return "openUser"
    default: return "none"
    }
}

func shouldShowBangumiPlayEpisodeSpec(hasHandler: Bool) -> Bool {
    hasHandler
}

func shouldShowBangumiFavoritePgcSpec(hasHandler: Bool) -> Bool {
    hasHandler
}

func resolveBangumiHubSearchPlaceholderResourceSpec() -> String {
    "w8h_search_hint"
}

func shouldEnableBangumiStatusBarScrollToTopSpec(hubVisible: Bool) -> Bool {
    hubVisible
}

func resolveBangumiHubRefreshPolicySpec() -> String {
    "pullRefreshPerTab"
}

func shouldCloseBangumiHubOnBackSpec(hubVisible: Bool) -> Bool {
    hubVisible
}

func resolveBangumiHubContentWidthModeSpec() -> String {
    "responsiveContentWidth"
}

func shouldShowBangumiSnackbarSpec(hasMessage: Bool) -> Bool {
    hasMessage
}

func resolveBangumiTabResourceKeysSpec() -> [String] {
    ["bangumi_tab_anime", "bangumi_tab_cinema"]
}