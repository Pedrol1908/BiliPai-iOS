import Foundation

/// 上游 space/SpaceDynamicLoadPolicy.kt 的 Swift 对照：空间动态展示态、搜索补拉、分页去重合并与可搜索纯文本构造。
enum SpaceDynamicPresentationState: String, Equatable {
    case loading = "LOADING"
    case content = "CONTENT"
    case empty = "EMPTY"
    case error = "ERROR"
}

let SPACE_DYNAMIC_SEARCH_PREFETCH_PAGE_LIMIT = 5
let SPACE_DYNAMIC_SEARCH_DEBOUNCE_MS: Int64 = 300

struct SpaceDynamicLoadItem: Equatable {
    var idStr: String
    var type: String = ""
    var authorName: String = ""
    var descText: String = ""
    var descRichNodes: [String] = []
    var majorTexts: [String] = []
    var origAuthorName: String = ""
    var origDescText: String = ""
    var origDescRichNodes: [String] = []
    var origMajorTexts: [String] = []
}

func shouldRequestInitialSpaceDynamicLoad(hasLoadedOnce: Bool, isLoading: Bool) -> Bool {
    !hasLoadedOnce && !isLoading
}

func resolveSpaceDynamicPresentationState(itemCount: Int, isLoading: Bool, hasLoadedOnce: Bool, lastLoadFailed: Bool) -> SpaceDynamicPresentationState {
    if itemCount > 0 { return .content }
    if isLoading || !hasLoadedOnce { return .loading }
    if lastLoadFailed { return .error }
    return .empty
}

/// Keep fetching more space dynamics while the query has no local matches.
func shouldPrefetchMoreSpaceDynamicsForSearch(query: String, matchCount: Int, hasMore: Bool, pagesFetchedForSearch: Int, maxPages: Int = SPACE_DYNAMIC_SEARCH_PREFETCH_PAGE_LIMIT) -> Bool {
    if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return false }
    if matchCount > 0 { return false }
    if !hasMore { return false }
    if pagesFetchedForSearch >= maxPages { return false }
    return true
}

func mergeSpaceDynamicPages(existing: [SpaceDynamicLoadItem], incoming: [SpaceDynamicLoadItem]) -> [SpaceDynamicLoadItem] {
    if incoming.isEmpty { return existing }
    if existing.isEmpty { return incoming }
    var seen = Set(existing.map { $0.idStr })
    var merged = existing
    for item in incoming where !item.idStr.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && seen.insert(item.idStr).inserted {
        merged.append(item)
    }
    return merged
}

func normalizeSpaceDynamicSearchQuery(_ query: String) -> String {
    query.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression).lowercased()
}

/// 正文节点连续拼接（不换行），否则跨节点的短语搜索会失败。
private func spaceContentSearchText(descText: String, richNodes: [String], majorTexts: [String]) -> String {
    var pieces: [String] = []
    let body = descText.isEmpty ? richNodes.joined() : descText
    if !body.isEmpty { pieces.append(body) }
    for text in majorTexts where !text.isEmpty { pieces.append(text) }
    return pieces.joined(separator: "\n")
}

func resolveSpaceDynamicSearchText(_ item: SpaceDynamicLoadItem) -> String {
    var lines: [String] = []
    let primary = spaceContentSearchText(descText: item.descText, richNodes: item.descRichNodes, majorTexts: item.majorTexts)
    if !primary.isEmpty { lines.append(primary) }
    let orig = spaceContentSearchText(descText: item.origDescText, richNodes: item.origDescRichNodes, majorTexts: item.origMajorTexts)
    if !orig.isEmpty { lines.append(orig) }
    if !item.origAuthorName.isEmpty { lines.append(item.origAuthorName) }
    if !item.authorName.isEmpty { lines.append(item.authorName) }
    if !item.type.isEmpty { lines.append(item.type) }
    if !item.idStr.isEmpty { lines.append(item.idStr) }
    return lines.joined(separator: "\n")
}

func filterSpaceDynamicItemsByQuery(_ items: [SpaceDynamicLoadItem], query: String) -> [SpaceDynamicLoadItem] {
    let normalizedQuery = normalizeSpaceDynamicSearchQuery(query)
    if normalizedQuery.isEmpty { return items }
    return items.filter { item in
        resolveSpaceDynamicSearchText(item).lowercased().contains(normalizedQuery)
    }
}