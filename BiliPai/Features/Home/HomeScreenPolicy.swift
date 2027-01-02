import Foundation

/// 上游 home/HomeScreen.kt 的 Swift 对照：首页（滚动请求枚举 HomeScrollRequest 与 LocalHomeScrollChannel；LocalHomeWallpaperBackdrop 与 BackdropReady/IsStatic/Viewport/Coordinates 组成壁纸背板上下文；LocalHomeScrollOffset 浮点状态与 LocalHomeFeedScrollInProgress；LocalOnHomeFirstCardDrawn 首卡绘制回调；首页承载顶栏 chrome 覆盖层、壁纸背板、分类页宿主、热门分页、抽屉宿主、信息流行动覆盖层、前台自动刷新、旧内容揭示、顶栏度量与刷新状态记忆、dock feed 发布与按页签枚举记忆瀑布流网格状态；返回门恢复与视频点击处理器；系统栏效果与底栏滚动效果；首页骨架内容记忆与信息流快照修饰符）。
enum HomeScreenSpecScrollRequest: String, CaseIterable {
    case top = "TOP"
    case refresh = "REFRESH"
    case nextPage = "NEXT_PAGE"
}

struct HomeScreenSpecWallpaperScope: Equatable {
    var backdropReady: Bool = false
    var isStatic: Bool = false
    var viewportWidth: Int = 0
    var viewportHeight: Int = 0
    var hasCoordinates: Bool = false
}

struct HomeScreenSpecChromeMetrics: Equatable {
    var topBarHeightDp: Float = 0
    var chromeAlpha: Float = 1
    var scrollOffsetPx: Float = 0
    var isFeedScrollInProgress: Bool = false
}

struct HomeScreenSpecGridKey: Hashable {
    let tab: String
    let isRegularLayout: Bool
}

func resolveHomeScreenSpecWallpaperScopeReady(scope: HomeScreenSpecWallpaperScope) -> Bool {
    scope.backdropReady && scope.viewportWidth > 0 && scope.viewportHeight > 0
}

func shouldHandleHomeScreenSpecScrollRequest(request: HomeScreenSpecScrollRequest, isCurrentPage: Bool) -> Bool {
    isCurrentPage && !request.rawValue.isEmpty
}

func resolveHomeScreenSpecGridKey(tab: String, isRegular: Bool) -> HomeScreenSpecGridKey {
    HomeScreenSpecGridKey(tab: tab, isRegularLayout: isRegular)
}

func resolveHomeScreenSpecChromeAlpha(scrollOffsetPx: Float, thresholdPx: Float) -> Float {
    guard thresholdPx > 0 else { return 1 }
    let progress = min(max(scrollOffsetPx / thresholdPx, 0), 1)
    return 1 - progress
}

func shouldAutoRefreshHomeScreenSpecOnForeground(isForeground: Bool, isPageActive: Bool, lastRefreshElapsedMs: Int64, thresholdMs: Int64) -> Bool {
    isForeground && isPageActive && lastRefreshElapsedMs >= thresholdMs
}

func shouldRevealHomeScreenSpecOldContent(hasNewContent: Bool, isRevealing: Bool) -> Bool {
    hasNewContent || isRevealing
}

func shouldNotifyHomeScreenSpecFirstCardDrawn(hasNotified: Bool, isFirstCardVisible: Bool) -> Bool {
    !hasNotified && isFirstCardVisible
}

func shouldDismissHomeScreenSpecDrawer(isOpen: Bool, backPressed: Bool) -> Bool {
    isOpen && backPressed
}

func resolveHomeScreenSpecDockFeedKey(tabId: String, isCurrentPage: Bool) -> String {
    tabId + "@" + (isCurrentPage ? "active" : "inactive")
}

func resolveHomeScreenSpecRefreshGate(allowUndo: Bool, elapsedSinceRefreshMs: Int64, undoTimeoutMs: Int64) -> Bool {
    allowUndo && elapsedSinceRefreshMs <= undoTimeoutMs
}