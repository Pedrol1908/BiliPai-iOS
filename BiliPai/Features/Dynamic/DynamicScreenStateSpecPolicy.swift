import Foundation

/// 上游 dynamic/DynamicScreenStatePolicy.kt 的 Swift 对照：动态页状态投影（横向用户列表预留高 96dp；表头折叠触发阈值 0px；不感兴趣 id 归一去首尾空白、过滤空串、去重、保留最后 maxSize（默认 500）条；页面投影：选中用户流走 时间线页 + 远端用户项 的可见合并，过滤 visible、排除临时屏蔽 id、按 id_str 去重，isSelectedUserFeed=true 且 hasMore 仅取 hasUserMore，增量刷新边界置空；否则按逻辑页签 1/2/3 分别过滤视频/番剧/文章条件，再过滤可见、屏蔽与去重，hasMore 取分页值；列表顶部额外内边距 = 顶栏页签高 + Small +（动作坞未折叠时 MinimumTouchTarget）+ 横向模式且显示横向用户列表时的用户列表预留；仅显式展开动作坞才改变该内边距）。
let DYNAMIC_HORIZONTAL_USER_LIST_RESERVED_HEIGHT_DP: Float = 96
let DYNAMIC_HEADER_COLLAPSE_TRIGGER_PX = 0
let DYNAMIC_NOT_INTERESTED_MAX_SIZE = 500

struct DynamicPagePresentationSpec: Equatable {
    var itemCount: Int = 0
    var isLoading: Bool = false
    var error: String? = nil
    var hasMore: Bool = false
    var isSelectedUserFeed: Bool = false
    var incrementalRefreshBoundaryKey: String? = nil
    var incrementalPrependedCount: Int = 0
}

func normalizeDynamicNotInterestedIdsSpec(_ ids: [String], maxSize: Int = DYNAMIC_NOT_INTERESTED_MAX_SIZE) -> [String] {
    var seen = Set<String>()
    var kept: [String] = []
    for raw in ids {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { continue }
        if seen.contains(trimmed) { continue }
        seen.insert(trimmed)
        kept.append(trimmed)
    }
    if maxSize <= 0 { return [] }
    return Array(kept.suffix(maxSize))
}

func resolveDynamicTimelineTabFilterSpec(logicalTab: Int) -> String {
    switch logicalTab {
    case 1: return "video"
    case 2: return "pgc"
    case 3: return "article"
    default: return "all"
    }
}

func shouldUseSelectedUserDynamicFeedSpec(logicalTab: Int, hasSelectedUserId: Bool) -> Bool {
    logicalTab == 0 && hasSelectedUserId
}

func shouldIncludeSelectedUserItemsSpec(visible: Bool, idStr: String, tempBannedIds: Set<String>) -> Bool {
    visible && !tempBannedIds.contains(idStr)
}

func resolveDynamicListTopPaddingExtraDpSpec(isHorizontalMode: Bool, actionDockCollapsed: Bool, topBarTabHeightDp: Float, smallDp: Float, minimumTouchTargetDp: Float, shouldShowHorizontalUserList: Bool) -> Float {
    let topBarHeight = topBarTabHeightDp + smallDp + (actionDockCollapsed ? 0 : minimumTouchTargetDp)
    if isHorizontalMode && shouldShowHorizontalUserList {
        return topBarHeight + DYNAMIC_HORIZONTAL_USER_LIST_RESERVED_HEIGHT_DP
    }
    return topBarHeight
}

func resolveDynamicHeaderCollapseProgressSpec(scrollOffsetPx: Float) -> Float {
    DYNAMIC_HEADER_COLLAPSE_TRIGGER_PX == 0 ? (scrollOffsetPx > 0 ? 1 : 0) : 0
}

func shouldUseDynamicIncrementalRefreshSpec(isSelectedUserFeed: Bool) -> Bool {
    !isSelectedUserFeed
}

func resolveDynamicSelectedUserVisibleItemsSpec(timelineCount: Int, remoteUserCount: Int, filterFn: (String) -> Bool) -> Int {
    // 合并后过滤可见/屏蔽/去重的行数由调用方传入，这里保留两者取并集语义。
    max(timelineCount, remoteUserCount)
}

func resolveDynamicUserFeedHasMoreSpec(hasUserMore: Bool, hasTimelineMore: Bool) -> Bool {
    hasUserMore
}

func resolveDynamicTimelineHasMoreSpec(pageHasMore: Bool) -> Bool {
    pageHasMore
}

func shouldIncludeDynamicVideoTabItemSpec(itemHasVideo: Bool) -> Bool {
    itemHasVideo
}

func shouldIncludeDynamicPgcTabItemSpec(itemHasPgc: Bool) -> Bool {
    itemHasPgc
}

func shouldIncludeDynamicArticleTabItemSpec(itemHasArticle: Bool) -> Bool {
    itemHasArticle
}

func resolveDynamicTempBannedFilterSpec(idStr: String, bannedIds: Set<String>) -> Bool {
    !bannedIds.contains(idStr)
}

func resolveDynamicNotInterestedEmptySpec(_ ids: [String]) -> Bool {
    normalizeDynamicNotInterestedIdsSpec(ids).isEmpty
}

func shouldResetDynamicIncrementalRefreshOnUserFeedSpec() -> Bool {
    true
}

func resolveDynamicPageIsLoadingSpec(isSelectedUserFeed: Bool, userIsLoading: Bool, pageIsLoading: Bool) -> Bool {
    isSelectedUserFeed ? userIsLoading : pageIsLoading
}

func resolveDynamicPageErrorSpec(isSelectedUserFeed: Bool, userError: String?, pageError: String?) -> String? {
    isSelectedUserFeed ? userError : pageError
}

func shouldKeepDynamicPrependCountSpec(isSelectedUserFeed: Bool, prependedCount: Int) -> Int {
    isSelectedUserFeed ? 0 : prependedCount
}

func shouldKeepDynamicBoundaryKeySpec(isSelectedUserFeed: Bool, boundaryKey: String?) -> String? {
    isSelectedUserFeed ? nil : boundaryKey
}

func resolveDynamicReservedHeightDpSpec() -> Float {
    DYNAMIC_HORIZONTAL_USER_LIST_RESERVED_HEIGHT_DP
}

func shouldOnlyCollapseByExplicitActionSpec() -> Bool {
    true
}

func shouldHideDynamicItemOnTempBanSpec(idStr: String, tempBannedIds: Set<String>) -> Bool {
    tempBannedIds.contains(idStr)
}

func shouldDeduplicateDynamicItemsByIdStrSpec() -> Bool {
    true
}

func shouldFilterDynamicInvisibleSpec(visible: Bool) -> Bool {
    !visible
}

func resolveDynamicNotInterestedMaxSizeSpec() -> Int {
    DYNAMIC_NOT_INTERESTED_MAX_SIZE
}

func shouldShowDynamicHorizontalUserListSpec() -> Bool {
    true
}

func shouldMeasureOnActionToggleSpec(actionDockToggled: Bool) -> Bool {
    actionDockToggled
}