import Foundation

/// 上游 video/ui/pager/PortraitPagerSwitchPolicy.kt 的 Swift 对照：竖屏分页提交/加载结果应用、媒体 ID、封面与暂停图标、锁定/滚动门控、进度与推荐预取合并。
let PORTRAIT_RECOMMENDATION_PREFETCH_THRESHOLD = 1
let PORTRAIT_VERTICAL_RECOMMENDATION_PREFETCH_THRESHOLD = 4
let PORTRAIT_VERTICAL_FILTER_CONCURRENCY = 8
let PORTRAIT_VERTICAL_RECOMMENDATION_FETCH_ATTEMPTS = 3
let PORTRAIT_RECENT_DIVERSITY_WINDOW_SIZE = 12
let PORTRAIT_MAX_RECENT_ITEMS_PER_OWNER = 2
private let portraitRecommendationStopWords: Set<String> = ["视频", "合集", "最新", "一个", "我们", "你们", "今天", "真的", "这个", "竖屏", "横屏", "官方", "完整版", "全集", "合集版"]

struct PortraitRecommendationItem: Equatable {
    var bvid: String
    var title: String = ""
    var coverUrl: String = ""
    var ownerMid: Int64 = 0
    var duration: Int = 0
}

func resolveCommittedPage(isScrollInProgress: Bool, currentPage: Int, lastCommittedPage: Int) -> Int? {
    if isScrollInProgress { return nil }
    if currentPage == lastCommittedPage { return nil }
    return currentPage
}

func shouldApplyLoadResult(requestGeneration: Int, activeGeneration: Int, expectedBvid: String, currentPlayingBvid: String?) -> Bool {
    requestGeneration == activeGeneration && expectedBvid == currentPlayingBvid
}

func resolvePortraitMediaId(bvid: String, cid: Int64 = 0) -> String {
    let normalized = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    return cid > 0 ? "\(normalized)#\(cid)" : normalized
}

func shouldSkipPortraitReloadForCurrentMedia(currentPlayingBvid: String?, targetBvid: String, currentPlayerMediaId: String?, targetCid: Int64 = 0, currentPlayingCid: Int64 = 0) -> Bool {
    let normalizedMediaId = currentPlayerMediaId?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if normalizedMediaId.isEmpty { return false }
    if currentPlayingBvid != targetBvid { return false }
    let expectedMediaId = resolvePortraitMediaId(bvid: targetBvid, cid: targetCid)
    if normalizedMediaId == expectedMediaId { return true }
    if normalizedMediaId == targetBvid {
        return (targetCid > 0 && targetCid == currentPlayingCid) || (targetCid <= 0 && currentPlayingCid <= 0)
    }
    return false
}

func shouldShowPortraitCover(isLoading: Bool, isCurrentPage: Bool, isPlayerReadyForThisVideo: Bool, hasRenderedFirstFrame: Bool, hasRenderedSurfaceFrame: Bool) -> Bool {
    if !isCurrentPage { return true }
    if isLoading && !hasRenderedFirstFrame { return true }
    return !isPlayerReadyForThisVideo || !hasRenderedFirstFrame || !hasRenderedSurfaceFrame
}

func shouldShowPortraitPauseIcon(isCurrentPage: Bool, isPlaying: Bool, playWhenReady: Bool, isLoading: Bool, isSeekGesture: Bool) -> Bool {
    if !isCurrentPage { return false }
    if isLoading || isSeekGesture || isPlaying || playWhenReady { return false }
    return true
}

/// A restored lock belongs to a video part, even after the list has been reordered.
func retainedPortraitLock(owner: String?, current: String?, inPip: Bool) -> String? {
    guard !inPip, let owner = owner else { return nil }
    if let current = current, current != owner { return nil }
    return owner
}

func shouldEnablePortraitPagerUserScroll(commentOverlayActive: Bool, upPreviewActive: Bool, screenLocked: Bool = false) -> Bool {
    !commentOverlayActive && !upPreviewActive && !screenLocked
}

func shouldBlockPortraitPagerScrollForCommentOverlay(commentSheetVisible: Bool, subReplyVisible: Bool, commentVisibilityProgress: Float, progressEpsilon: Float = 0.001, detailSheetVisible: Bool = false) -> Bool {
    detailSheetVisible || commentSheetVisible || subReplyVisible || commentVisibilityProgress > progressEpsilon
}

func shouldRestorePortraitLongPressSpeed(isLongPressing: Bool, isCurrentPage: Bool) -> Bool {
    isLongPressing && !isCurrentPage
}

func resolvePortraitInitialProgressPosition(isFirstPage: Bool, initialStartPositionMs: Int64) -> Int64 {
    isFirstPage ? max(initialStartPositionMs, 0) : 0
}

func shouldLoadMorePortraitRecommendations(committedPage: Int, totalItemsCount: Int, isLoadingMoreRecommendations: Bool, prefetchThreshold: Int = PORTRAIT_RECOMMENDATION_PREFETCH_THRESHOLD) -> Bool {
    if isLoadingMoreRecommendations { return false }
    if committedPage < 0 || totalItemsCount <= 0 { return false }
    let lastTriggerIndex = max(totalItemsCount - 1 - prefetchThreshold, 0)
    return committedPage >= lastTriggerIndex
}

func resolvePortraitRecommendationPrefetchThreshold(onlyVerticalRecommendations: Bool) -> Int {
    onlyVerticalRecommendations ? PORTRAIT_VERTICAL_RECOMMENDATION_PREFETCH_THRESHOLD : PORTRAIT_RECOMMENDATION_PREFETCH_THRESHOLD
}

func resolvePortraitRecommendationFetchAttemptLimit(onlyVerticalRecommendations: Bool) -> Int {
    onlyVerticalRecommendations ? PORTRAIT_VERTICAL_RECOMMENDATION_FETCH_ATTEMPTS : 1
}

private func portraitTitleKeywords(_ title: String) -> Set<String> {
    let cleaned = title.lowercased().filter { $0.isLetter || $0.isNumber }
    var keywords = Set<String>()
    var buffer = ""
    func flush() {
        if buffer.count >= 2 && !portraitRecommendationStopWords.contains(buffer) { keywords.insert(buffer) }
        buffer = ""
    }
    for ch in cleaned {
        if ch.unicodeScalars.allSatisfy({ $0.value >= 0x4E00 && $0.value <= 0x9FFF }) {
            buffer.append(ch)
            if buffer.count >= 2 { flush() }
        } else { flush() }
    }
    flush()
    return keywords
}

private func portraitTitlesSimilar(_ a: String, _ b: String) -> Bool {
    let na = a.lowercased().filter { $0.isLetter || $0.isNumber }
    let nb = b.lowercased().filter { $0.isLetter || $0.isNumber }
    if na.isEmpty || nb.isEmpty { return false }
    if na == nb { return true }
    let ka = portraitTitleKeywords(a), kb = portraitTitleKeywords(b)
    if ka.isEmpty || kb.isEmpty { return false }
    let intersection = ka.intersection(kb).count
    let union = ka.union(kb).count
    return Double(intersection) / Double(max(union, 1)) >= 0.6
}

/// 去重合并推荐项：相同 bvid、相似标题或最近窗口内同 UP 超上限的条目跳过。
func mergePortraitRecommendationAppendItems(currentBvid: String, existingBvids: Set<String>, existingRecommendations: [PortraitRecommendationItem], fetchedRecommendations: [PortraitRecommendationItem], maxPerOwner: Int = PORTRAIT_MAX_RECENT_ITEMS_PER_OWNER) -> [PortraitRecommendationItem] {
    var accepted = existingRecommendations.filter { !$0.bvid.isEmpty }
    var seenBvids = existingBvids.union(accepted.map { $0.bvid })
    seenBvids.insert(currentBvid)
    for candidate in fetchedRecommendations {
        if candidate.bvid.isEmpty || seenBvids.contains(candidate.bvid) { continue }
        if accepted.suffix(PORTRAIT_RECENT_DIVERSITY_WINDOW_SIZE).contains(where: { portraitTitlesSimilar($0.title, candidate.title) }) { continue }
        if candidate.ownerMid > 0 {
            let ownerCount = accepted.suffix(PORTRAIT_RECENT_DIVERSITY_WINDOW_SIZE).filter { $0.ownerMid == candidate.ownerMid }.count
            if ownerCount >= maxPerOwner { continue }
        }
        seenBvids.insert(candidate.bvid)
        accepted.append(candidate)
    }
    return accepted
}