import Foundation

/// 上游 space/SpaceScreen.kt 的 Swift 对照：UP 空间页（多张头图自动轮播间隔 4000ms；课堂页签骨架行与真实行共用 contentType "space_cheese_row" 以便原地替换不重建列表；页面参数含 mid、targetBvid、onBack 与视频/评论链接/音频/番剧/课堂/网页/网页视频/直播/用户/话题/话题关键词/动态详情/专栏/专栏合集/赛事/查看全部/点赞视频/私信/关注/粉丝/充电排行/舰长/账号页等回调与 viewModel、共享转场作用域与 contentTransitionReady；粉丝管理 ViewModel 以 fan_management_{mid} 为 key，状态按账号身份校验不符则回退空状态；移除粉丝确认、预约、返回刷新标记按 (mid, fanIdentity) 记忆；ON_RESUME 刷新空间观看历史并在标记置位时刷新头部；启动即加载粉丝模型；空间反馈经 Bulletin 或 Snackbar 且过滤空白；主 Tab 上下内边距 6dp/2dp；贡献视频排序图标按 VideoSortOrder 映射；贡献布局支持判定与切换动作；合集与系列条目转为空间视频条目；观看历史行与弹层；聚合媒体卡、聚合海报卡、置顶视频卡、公告卡、合集预览卡、收藏夹行、番剧卡、课堂卡与骨架、收藏摘要卡、官方标签、徽标芯片、关系统计头部与操作等组件）。
let SPACE_SCREEN_SPEC_BANNER_AUTO_ROTATE_INTERVAL_MS: Int64 = 4_000
let SPACE_SCREEN_SPEC_CHEESE_ROW_CONTENT_TYPE = "space_cheese_row"
let SPACE_SCREEN_SPEC_MAIN_TAB_TOP_PADDING_DP: Float = 6
let SPACE_SCREEN_SPEC_MAIN_TAB_BOTTOM_PADDING_DP: Float = 2

struct SpaceScreenSpecParams: Equatable {
    let mid: Int64
    var targetBvid: String? = nil
    var hasSharedTransitionScope: Bool = false
    var hasAnimatedVisibilityScope: Bool = false
    var contentTransitionReady: Bool = true
}

func resolveSpaceScreenSpecFanManagementViewModelKey(mid: Int64) -> String {
    "fan_management_" + String(mid)
}

func shouldAcceptSpaceScreenSpecFanState(rawIdentity: String, currentIdentity: String) -> Bool {
    rawIdentity == currentIdentity
}

func shouldShowSpaceScreenSpecRemoveFanConfirm(showRemoveFanConfirm: Bool, mid: Int64) -> Bool {
    showRemoveFanConfirm && mid > 0
}

func shouldRefreshSpaceScreenSpecProfileOnResume(flag: Bool) -> Bool {
    flag
}

func resolveSpaceScreenSpecVideoSortIconName(order: String) -> String {
    switch order {
    case "CLICK": return "TrendingUp"
    case "PUBDATE": return "Schedule"
    default: return "Sort"
    }
}

func shouldSupportsSpaceScreenSpecContributionVideoLayout(subTab: SpaceViewModelSpecSubTab) -> Bool {
    subTab == .video || subTab == .seasonVideo || subTab == .series || subTab == .ugcSeason
}

func resolveSpaceScreenSpecContributionLayoutToggleTitle(isGrid: Bool) -> String {
    isGrid ? "列表视图" : "网格视图"
}

func shouldShowSpaceScreenSpecFeedback(message: String) -> Bool {
    !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveSpaceScreenSpecBannerRotationIntervalMs(hasMultipleBanners: Bool) -> Int64 {
    hasMultipleBanners ? SPACE_SCREEN_SPEC_BANNER_AUTO_ROTATE_INTERVAL_MS : 0
}

func shouldShowSpaceScreenSpecWatchHistorySheet(show: Bool, itemCount: Int) -> Bool {
    show || itemCount > 0
}

func resolveSpaceScreenSpecTargetVideoHighlightBvid(targetBvid: String?, currentBvid: String) -> Bool {
    guard let targetBvid = targetBvid else { return false }
    return !targetBvid.isEmpty && targetBvid == currentBvid
}