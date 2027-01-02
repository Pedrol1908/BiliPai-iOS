import Foundation

/// 上游 dynamic/DynamicViewModel.kt 的 Swift 对照：动态页 ViewModel 策略（关注列表每页 50；文案资源缺失回退 fallback；启动加载计划：立即刷新动态与直播状态、不立即拉关注列表、关注水合延迟 1200ms、初始关注页数上限 1；关注页数上限启动水合期为 1、否则为 3；更新基线推进条件为显示刷新指示或（刷新且页面活跃）；关注列表加载完毕判定为返回条数小于页大小或累计数达到报告总数；侧边栏用户含 uid/昵称/头像/直播中/最近活跃时间/置顶/隐藏/直播间 id 与标题；动态 UiState 含列表、选中 UP 动态、时间线请求类型默认 all、加载与错误/用户加载与用户错误、有更多与用户有更多、用户已加载页数、增量刷新边界键与前置条数、错误来源、时间线分页映射、不感兴趣动态 id 集合（持久化后刷新重启仍过滤）、关注 UP 更新 mid 集合；时间线分页态含列表/加载/错误/有更多/增量边界/错误来源/缓存占位标记）。
let DYNAMIC_VIEW_MODEL_SPEC_FOLLOWINGS_PAGE_SIZE = 50
let DYNAMIC_VIEW_MODEL_SPEC_FOLLOWINGS_HYDRATION_DELAY_MS: Int64 = 1_200

struct DynamicViewModelSpecStartupLoadPlan: Equatable {
    let refreshFeedImmediately: Bool
    let loadLiveStatusImmediately: Bool
    let loadFollowingsImmediately: Bool
    let followingsHydrationDelayMs: Int64
    let initialFollowingsPageLimit: Int
}

func resolveDynamicViewModelSpecStartupLoadPlan() -> DynamicViewModelSpecStartupLoadPlan {
    DynamicViewModelSpecStartupLoadPlan(refreshFeedImmediately: true, loadLiveStatusImmediately: true, loadFollowingsImmediately: false, followingsHydrationDelayMs: DYNAMIC_VIEW_MODEL_SPEC_FOLLOWINGS_HYDRATION_DELAY_MS, initialFollowingsPageLimit: 1)
}

func shouldAdvanceDynamicViewModelSpecUpdateBaselineOnFeedLoad(refresh: Bool, showRefreshIndicator: Bool, isPageActive: Bool) -> Bool {
    showRefreshIndicator || (refresh && isPageActive)
}

func resolveDynamicViewModelSpecFollowingsPageLimit(isStartupHydration: Bool) -> Int {
    isStartupHydration ? 1 : 3
}

func hasLoadedAllDynamicViewModelSpecFollowings(pageSize: Int, accumulatedCount: Int, reportedTotal: Int) -> Bool {
    pageSize < DYNAMIC_VIEW_MODEL_SPEC_FOLLOWINGS_PAGE_SIZE || (reportedTotal > 0 && accumulatedCount >= reportedTotal)
}

struct DynamicViewModelSpecSidebarUser: Equatable {
    let uid: Int64
    let name: String
    let face: String
    var isLive: Bool = false
    var lastActiveTs: Int64 = 0
    var isPinned: Bool = false
    var isHidden: Bool = false
    var liveRoomId: Int64 = 0
    var liveRoomTitle: String = ""
}

struct DynamicViewModelSpecTimelinePageState: Equatable {
    var isLoading: Bool = false
    var error: String? = nil
    var hasMore: Bool = true
    var incrementalRefreshBoundaryKey: String? = nil
    var incrementalPrependedCount: Int = 0
    var errorSource: String = "NONE"
    var isCachePlaceholder: Bool = false
}

struct DynamicViewModelSpecUiState: Equatable {
    var timelineRequestType: String = "all"
    var isLoading: Bool = false
    var error: String? = nil
    var userIsLoading: Bool = false
    var userError: String? = nil
    var hasMore: Bool = true
    var hasUserMore: Bool = true
    var userLoadedPageCount: Int = 0
    var incrementalRefreshBoundaryKey: String? = nil
    var incrementalPrependedCount: Int = 0
    var errorSource: String = "NONE"
    var tempBannedDynamicIds: Set<String> = []
    var uplistUpdateMids: Set<Int64> = []
}

func filterDynamicViewModelSpecBannedItems<T>(_ items: [T], idOf: (T) -> String, banned: Set<String>) -> [T] {
    items.filter { !banned.contains(idOf($0)) }
}

func shouldRefreshDynamicViewModelSpecUserTimeline(isLoading: Bool, hasMore: Bool) -> Bool {
    !isLoading && hasMore
}