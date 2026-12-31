import Foundation

/// 上游 SearchVideoFilterPolicy.kt 的 Swift 对照：搜索视频筛选选项/分区/发布时间范围、时长选择与筛选条/类型标签滚动布局。
enum SearchVideoPubTimeType: Equatable {
    case all, day, week, halfYear, custom
    var label: String {
        switch self { case .all: return "不限"; case .day: return "最近一天"; case .week: return "最近一周"; case .halfYear: return "最近半年"; case .custom: return "自定义" }
    }
}

enum SearchOrder: Equatable { case totalrank, click, pubdate, dm, stow, scores, attention }
enum SearchDuration: Equatable { case all, under10min, tenTo30min, thirtyTo60min, over60min }
enum SearchLandingSection: Equatable { case trending, history, discover }

struct SearchVideoZoneOption: Equatable { let tid: Int; let label: String }
struct SearchPubTimeRange: Equatable { let beginEpochSeconds: Int64?; let endEpochSeconds: Int64? }

let SEARCH_VIDEO_FILTER_MIN_VISIBLE_ITEM_COUNT = 3
let SEARCH_VIDEO_FILTER_PREFERRED_FULL_ROW_MIN_WIDTH_DP = 80
let SEARCH_TYPE_TAB_MIN_VISIBLE_ITEM_COUNT = 5
let SEARCH_TYPE_TAB_PREFERRED_FULL_ROW_MIN_WIDTH_DP = 64

func resolveSearchLandingSectionOrder() -> [SearchLandingSection] { [.trending, .history, .discover] }

func resolveSearchOrderChipLabel(_ order: SearchOrder) -> String {
    switch order {
    case .totalrank: return "默认排序"
    case .click: return "播放多"
    case .pubdate: return "新发布"
    case .dm: return "弹幕多"
    case .stow: return "收藏多"
    case .scores: return "评论多"
    case .attention: return "喜欢多"
    }
}

func resolveSearchDurationChipLabel(_ duration: SearchDuration) -> String {
    switch duration {
    case .all: return "全部时长"
    case .under10min: return "0-10分钟"
    case .tenTo30min: return "10-30分钟"
    case .thirtyTo60min: return "30-60分钟"
    case .over60min: return "60分钟+"
    }
}

func resolveSearchVideoOrderOptions() -> [SearchOrder] { [.totalrank, .click, .pubdate, .dm, .stow, .scores] }
func resolveSearchVideoDurationOptions() -> [SearchDuration] { [.all, .under10min, .tenTo30min, .thirtyTo60min, .over60min] }

func resolveSearchVideoZoneOptions() -> [SearchVideoZoneOption] {
    [(0, "全部"), (1, "动画"), (13, "番剧"), (167, "国创"), (3, "音乐"), (129, "舞蹈"), (4, "游戏"), (36, "知识"), (188, "科技"), (234, "运动"), (223, "汽车"), (160, "生活"), (221, "美食"), (217, "动物"), (119, "鬼畜"), (115, "时尚"), (202, "资讯"), (5, "娱乐"), (181, "影视"), (177, "记录"), (23, "电影"), (11, "电视")].map { SearchVideoZoneOption(tid: $0.0, label: $0.1) }
}

func resolveSearchVideoZoneLabel(tid: Int) -> String {
    resolveSearchVideoZoneOptions().first { $0.tid == tid }?.label ?? (tid == 0 ? "全部" : "分区\(tid)")
}

func resolveSearchPubTimeRange(type: SearchVideoPubTimeType, nowMillis: Int64 = Int64(Date().timeIntervalSince1970 * 1000), customBeginEpochSeconds: Int64? = nil, customEndEpochSeconds: Int64? = nil) -> SearchPubTimeRange {
    if type == .all { return SearchPubTimeRange(beginEpochSeconds: nil, endEpochSeconds: nil) }
    if type == .custom { return SearchPubTimeRange(beginEpochSeconds: customBeginEpochSeconds, endEpochSeconds: customEndEpochSeconds) }
    let calendar = Calendar.current
    let nowDate = Date(timeIntervalSince1970: Double(nowMillis) / 1000)
    let dayOffset: Int
    switch type { case .day: dayOffset = 0; case .week: dayOffset = 6; case .halfYear: dayOffset = 179; default: dayOffset = 0 }
    var endComps = calendar.dateComponents([.year, .month, .day], from: nowDate)
    endComps.hour = 23; endComps.minute = 59; endComps.second = 59; endComps.nanosecond = 999_000_000
    let endDate = calendar.date(from: endComps) ?? nowDate
    let shifted = calendar.date(byAdding: .day, value: -dayOffset, to: nowDate) ?? nowDate
    var beginComps = calendar.dateComponents([.year, .month, .day], from: shifted)
    beginComps.hour = 0; beginComps.minute = 0; beginComps.second = 0; beginComps.nanosecond = 0
    let beginDate = calendar.date(from: beginComps) ?? shifted
    return SearchPubTimeRange(beginEpochSeconds: Int64(beginDate.timeIntervalSince1970), endEpochSeconds: Int64(endDate.timeIntervalSince1970))
}

func resolveSearchDurationSelection(selected: SearchDuration) -> Set<SearchDuration> { selected == .all ? [] : [selected] }

func resolveSelectedSearchDuration(durations: Set<SearchDuration>) -> SearchDuration {
    if durations.isEmpty || durations.contains(.all) { return .all }
    return durations.first { $0 != .all } ?? .all
}

func hasActiveSearchVideoFilters(durations: Set<SearchDuration>, videoTid: Int, pubTimeType: SearchVideoPubTimeType) -> Bool {
    !durations.isEmpty || videoTid != 0 || pubTimeType != .all
}

func shouldScrollSearchVideoFilter(itemCount: Int, viewportWidthDp: Int, preferredFullRowMinWidthDp: Int = SEARCH_VIDEO_FILTER_PREFERRED_FULL_ROW_MIN_WIDTH_DP) -> Bool {
    if itemCount <= 0 || viewportWidthDp <= 0 { return false }
    return (viewportWidthDp / itemCount) < preferredFullRowMinWidthDp
}

func resolveSearchVideoFilterAdaptiveItemWidthDp(itemCount: Int, viewportWidthDp: Int, visibleItemCount: Int = SEARCH_VIDEO_FILTER_MIN_VISIBLE_ITEM_COUNT) -> Int {
    if itemCount <= 0 || viewportWidthDp <= 0 { return 80 }
    return max(viewportWidthDp / max(visibleItemCount, 1), 64)
}

func resolveSearchVideoFilterDragScrollDeltaPx(indicatorPosition: Float, itemWidthPx: Float, viewportWidthPx: Float, currentScrollPx: Float, containerHorizontalPaddingPx: Float = 0, edgePaddingPx: Float = 0) -> Float {
    if itemWidthPx <= 0 || viewportWidthPx <= 0 { return 0 }
    let indicatorLeftPx = containerHorizontalPaddingPx + indicatorPosition * itemWidthPx - currentScrollPx
    let indicatorRightPx = indicatorLeftPx + itemWidthPx
    if indicatorLeftPx < edgePaddingPx { return indicatorLeftPx - edgePaddingPx }
    if indicatorRightPx > viewportWidthPx - edgePaddingPx { return indicatorRightPx - (viewportWidthPx - edgePaddingPx) }
    return 0
}

func shouldScrollSearchTypeTabs(itemCount: Int, viewportWidthDp: Int, preferredFullRowMinWidthDp: Int = SEARCH_TYPE_TAB_PREFERRED_FULL_ROW_MIN_WIDTH_DP) -> Bool {
    if itemCount <= 0 || viewportWidthDp <= 0 { return false }
    return (viewportWidthDp / itemCount) < preferredFullRowMinWidthDp
}

func resolveSearchTypeTabAdaptiveItemWidthDp(itemCount: Int, viewportWidthDp: Int, visibleItemCount: Int = SEARCH_TYPE_TAB_MIN_VISIBLE_ITEM_COUNT) -> Int {
    if itemCount <= 0 || viewportWidthDp <= 0 { return 68 }
    let rawWidthDp = viewportWidthDp / max(visibleItemCount, 1)
    return min(max(rawWidthDp, 60), 80)
}

func resolveSearchTypeTabDragScrollDeltaPx(indicatorPosition: Float, itemWidthPx: Float, viewportWidthPx: Float, currentScrollPx: Float, containerHorizontalPaddingPx: Float = 0, edgePaddingPx: Float = 0) -> Float {
    resolveSearchVideoFilterDragScrollDeltaPx(indicatorPosition: indicatorPosition, itemWidthPx: itemWidthPx, viewportWidthPx: viewportWidthPx, currentScrollPx: currentScrollPx, containerHorizontalPaddingPx: containerHorizontalPaddingPx, edgePaddingPx: edgePaddingPx)
}