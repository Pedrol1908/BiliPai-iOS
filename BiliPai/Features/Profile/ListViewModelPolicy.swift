import Foundation

/// 上游 list/ListViewModel.kt 的 Swift 对照：通用列表状态（20 每页与单条分页、加载开始清错规则、历史渲染/查找 key 与 unknown 回退、列表类型 all→nil 归一、历史删除 3 次/300ms 线性退避）。
let LIST_FEED_PAGE_SIZE = 20
let LIST_SINGLE_ITEM_PAGE_SIZE = 1
let HISTORY_DELETE_MAX_ATTEMPTS = 3
let HISTORY_DELETE_RETRY_BASE_DELAY_MS: Int64 = 300
let HISTORY_DELETE_FAILED_MESSAGE = "删除历史失败"

struct ListUiStateSpec: Equatable {
    var title: String = ""
    var isLoading: Bool = false
    var error: String? = nil
    var canRemoveItems: Bool = true
    var loadMoreError: String? = nil
}

struct ListLoadStartSpec: Equatable {
    let setsLoadingTrue: Bool
    let clearsError: Bool
    let clearsLoadMoreError: Bool
}

func resolveListLoadStartStateSpec(showLoading: Bool, hasItems: Bool) -> ListLoadStartSpec {
    let shouldShowLoading = showLoading || !hasItems
    return ListLoadStartSpec(setsLoadingTrue: shouldShowLoading, clearsError: true, clearsLoadMoreError: true)
}

func resolveHistoryRenderKeySpec(bvid: String, id: Int64, matchedRenderKey: String?) -> String {
    let trimmedBvid = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    if !trimmedBvid.isEmpty { return trimmedBvid }
    if let matched = matchedRenderKey?.trimmingCharacters(in: .whitespacesAndNewlines), !matched.isEmpty { return matched }
    return "unknown_\(max(id, 0))"
}

func resolveHistoryLookupKeySpec(bvid: String, renderKey: String) -> String {
    let trimmedBvid = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    if !trimmedBvid.isEmpty { return trimmedBvid }
    return renderKey
}

func normalizeHistoryListTypeSpec(_ type: String?) -> String? {
    guard let raw = type else { return nil }
    let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.isEmpty || trimmed.lowercased() == "all" { return nil }
    return trimmed
}

func resolveHistoryDeleteRetryDelayMsSpec(attempt: Int) -> Int64? {
    if attempt >= HISTORY_DELETE_MAX_ATTEMPTS - 1 { return nil }
    return HISTORY_DELETE_RETRY_BASE_DELAY_MS * Int64(attempt + 1)
}