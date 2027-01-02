import Foundation

/// 上游 space/SpaceLoadPolicy.kt 的 Swift 对照：空间加载策略（动态/投稿视频搜索范围、聚合卡视频 id 多级回退、最早/最新分页与反转、共享过渡键、980/1280/720dp 宽度、1125:396 横幅与 135dp 头高）。
let SPACE_CONTENT_MAX_WIDTH_DP = 980
let SPACE_EXPANDED_CONTENT_MAX_WIDTH_DP = 1280
let SPACE_LIST_CONTENT_MAX_WIDTH_DP = 720
let SPACE_DYNAMIC_MIN_COLUMN_WIDTH_DP: Float = 360
let SPACE_DYNAMIC_MAX_COLUMNS = 3
let SPACE_BANNER_ASPECT_RATIO: Float = 1125.0 / 396.0
let SPACE_HEADER_HEIGHT_DP: Float = 135
let SPACE_WIDE_BANNER_MAX_HEIGHT_DP: Float = 135

enum SpaceSearchScopeSpec: String, Equatable { case none = "NONE", dynamic = "DYNAMIC", video = "VIDEO" }

func resolveSpaceSearchScopeSpec(mainTab: String, subTab: String) -> SpaceSearchScopeSpec {
    if mainTab == "DYNAMIC" { return .dynamic }
    if mainTab == "CONTRIBUTION" && subTab == "VIDEO" { return .video }
    return .none
}

func resolveSpaceSearchPlaceholderSpec(_ scope: SpaceSearchScopeSpec) -> String {
    switch scope {
    case .dynamic: return "搜索 TA 的动态"
    case .video: return "搜索 TA 的视频"
    case .none: return ""
    }
}

func resolveSpaceSearchBarGridItemIndexSpec(_ scope: SpaceSearchScopeSpec) -> Int? {
    scope == .none ? nil : 1
}

func shouldShowSpaceSearchEntrySpec(scope: SpaceSearchScopeSpec, isSearchMode: Bool) -> Bool {
    scope != .none && !isSearchMode
}

func resolveSpaceSearchBarRevealScrollOffsetPxSpec(topBarHeightPx: Int, extraVisibleMarginPx: Int) -> Int {
    -(max(topBarHeightPx, 0) + max(extraVisibleMarginPx, 0))
}

func shouldApplySpaceLoadResultSpec(requestMid: Int64, activeMid: Int64, requestGeneration: Int64, activeGeneration: Int64) -> Bool {
    requestMid > 0 && requestMid == activeMid && requestGeneration == activeGeneration
}

func resolveSpaceArchiveSharedTransitionKeySpec(_ bvid: String) -> String? {
    let trimmed = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
}

func resolveSpaceAggregateLazyItemKeySpec(section: String, index: Int, aid: Int64, bvid: String) -> String {
    "\(section)_\(aid)_\(bvid)_\(index)"
}

func resolveSpaceAggregateVideoIdSpec(bvid: String, goto: String, uri: String, param: String, aid: Int64) -> String? {
    let trimmedBvid = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    if !trimmedBvid.isEmpty { return trimmedBvid }
    let isVideoArchive = ["av", "video", "archive"].contains(goto.lowercased())
    let hasExplicitVideoUri = uri.lowercased().contains("/video/")
    if !isVideoArchive && !hasExplicitVideoUri { return nil }
    for candidate in [uri, param] {
        let value = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.isEmpty { continue }
        if let range = value.range(of: "BV[0-9A-Za-z]{10}", options: .regularExpression) { return String(value[range]) }
        if let range = value.range(of: "av[0-9]+", options: .regularExpression) { return String(value[range]) }
    }
    if isVideoArchive {
        if let parsed = Int64(param.trimmingCharacters(in: .whitespacesAndNewlines)), parsed > 0 { return "av\(parsed)" }
        if aid > 0 { return "av\(aid)" }
    }
    return nil
}

func resolveSpaceVideoLastPage(totalCount: Int, pageSize: Int) -> Int {
    guard pageSize > 0, totalCount > 0 else { return 0 }
    return (totalCount + pageSize - 1) / pageSize
}

func resolveInitialSpaceVideoPageSpec(order: String, totalCount: Int, pageSize: Int) -> Int {
    let last = resolveSpaceVideoLastPage(totalCount: totalCount, pageSize: pageSize)
    return order == "OLDEST_PUBDATE" ? last : 1
}

func resolveNextSpaceVideoPageSpec(order: String, currentPage: Int, totalCount: Int, pageSize: Int) -> Int? {
    let last = resolveSpaceVideoLastPage(totalCount: totalCount, pageSize: pageSize)
    if last <= 0 { return nil }
    if order == "OLDEST_PUBDATE" { return currentPage > 1 ? currentPage - 1 : nil }
    return currentPage < last ? currentPage + 1 : nil
}

func normalizeSpaceVideoPageSpec(order: String, videos: [String]) -> [String] {
    order == "OLDEST_PUBDATE" ? Array(videos.reversed()) : videos
}