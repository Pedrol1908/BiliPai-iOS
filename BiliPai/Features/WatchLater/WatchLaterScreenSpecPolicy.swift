import Foundation

/// 上游 watchlater/WatchLaterScreen.kt 的 Swift 对照：稍后再看页（时长格式化；封面 URL 修复 // 补 https:、http:// 改 https://；删除失败最多重试 3 次且指数退避基数 850ms；排序图标 FORWARD→Schedule、REVERSE→History、DURATION_ASC/DESC→Timer、PUBDATE_DESC→Schedule、VIEW_DESC→PlayCircleOutline；可重试删除错误码 -412/-352/-509/22015/34004 或消息含 频繁/过快/风控/稍后/too many/rate；全部播放起点取首项 bvid 与 cid；目标解析找不到时回退给定 bvid 与不小于 0 的 cid；标题模板 稍后再看 (N)；UiState 含列表/总数/加载与刷新与多选与加载更多/页码默认 1/hasMore/过滤 ALL/查询空/排序 FORWARD/收藏夹列表/转移加载/错误与加载更多错误/已播放消失 id 集合；页面激活且需账号重载时触发 loadData）。
let WATCH_LATER_SCREEN_SPEC_DELETE_MAX_ATTEMPTS = 3
let WATCH_LATER_SCREEN_SPEC_DELETE_RETRY_BASE_DELAY_MS: Int64 = 850

struct WatchLaterScreenSpecPlaybackTarget: Equatable {
    let bvid: String
    let cid: Int64
    let resumePositionMs: Int64
}

struct WatchLaterScreenSpecItem: Equatable {
    let bvid: String
    let cid: Int64
    let title: String
    let cover: String
    let durationSeconds: Int
}

struct WatchLaterScreenSpecUiState: Equatable {
    var items: [WatchLaterScreenSpecItem] = []
    var totalCount: Int? = nil
    var isLoading: Bool = false
    var isRefreshing: Bool = false
    var isManaging: Bool = false
    var isLoadingMore: Bool = false
    var page: Int = 1
    var hasMore: Bool = false
    var filter: String = "ALL"
    var query: String = ""
    var sortOrder: String = "FORWARD"
    var favoriteFolderCount: Int = 0
    var isTransferLoading: Bool = false
    var error: String? = nil
    var loadMoreError: String? = nil
    var dissolvingIds: Set<String> = []
}

func formatWatchLaterScreenSpecDuration(seconds: Int) -> String {
    let total = max(0, seconds)
    let hours = total / 3600
    let minutes = (total % 3600) / 60
    let remaining = total % 60
    if hours > 0 { return String(format: "%d:%02d:%02d", hours, minutes, remaining) }
    return String(format: "%d:%02d", minutes, remaining)
}

func fixWatchLaterScreenSpecCoverUrl(_ url: String?) -> String {
    guard let url = url, !url.isEmpty else { return "" }
    if url.hasPrefix("//") { return "https:" + url }
    if url.hasPrefix("http://") { return "https://" + url.dropFirst(7) }
    return url
}

func resolveWatchLaterScreenSpecSortIconName(order: String) -> String {
    switch order {
    case "FORWARD": return "Schedule"
    case "REVERSE": return "History"
    case "DURATION_ASC", "DURATION_DESC": return "Timer"
    case "PUBDATE_DESC": return "Schedule"
    case "VIEW_DESC": return "PlayCircleOutline"
    default: return "Schedule"
    }
}

func isRetryableWatchLaterScreenSpecDeleteError(code: Int, message: String) -> Bool {
    let retryableCodes: Set<Int> = [-412, -352, -509, 22015, 34004]
    if retryableCodes.contains(code) { return true }
    if message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
    let lowered = message.lowercased()
    let needles = ["频繁", "过快", "风控", "稍后", "too many", "rate"]
    return needles.contains { lowered.contains($0.lowercased()) }
}

func resolveWatchLaterScreenSpecDeleteRetryDelayMs(attempt: Int) -> Int64 {
    let index = max(0, attempt - 1)
    return WATCH_LATER_SCREEN_SPEC_DELETE_RETRY_BASE_DELAY_MS * Int64(1 << min(index, 4))
}

func resolveWatchLaterScreenSpecPlayAllStartTarget(items: [WatchLaterScreenSpecItem]) -> (bvid: String, cid: Int64)? {
    guard let first = items.first else { return nil }
    return (first.bvid, first.cid)
}

func resolveWatchLaterScreenSpecPlaybackTarget(items: [WatchLaterScreenSpecItem], bvid: String, fallbackCid: Int64 = 0) -> WatchLaterScreenSpecPlaybackTarget {
    if let found = items.first(where: { $0.bvid == bvid }) {
        return WatchLaterScreenSpecPlaybackTarget(bvid: found.bvid, cid: max(0, found.cid), resumePositionMs: 0)
    }
    return WatchLaterScreenSpecPlaybackTarget(bvid: bvid, cid: max(0, fallbackCid), resumePositionMs: 0)
}

func resolveWatchLaterScreenSpecTitle(itemCount: Int) -> String {
    "稍后再看 (" + String(max(0, itemCount)) + ")"
}

func shouldReloadWatchLaterScreenSpecOnPageActive(isActive: Bool, needsAccountReload: Bool) -> Bool {
    isActive && needsAccountReload
}

func filterWatchLaterScreenSpecItems(items: [WatchLaterScreenSpecItem], query: String) -> [WatchLaterScreenSpecItem] {
    let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return items }
    return items.filter { $0.title.localizedCaseInsensitiveContains(trimmed) }
}