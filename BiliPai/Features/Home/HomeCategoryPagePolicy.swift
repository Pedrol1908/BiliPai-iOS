import Foundation

/// 上游 home/HomeCategoryPage.kt 的 Swift 对照：首页分类页（网格键与防重键、Java 风格标题哈希、对齐行切分与分隔条优先、懒加载 key→范围映射、旧内容网格下标偏移、预加载 4 项与游客登录横幅门控）。
struct HomeCategoryVideoRefSpec: Equatable {
    let bvid: String
    let id: Int64
    let aid: Int64
    let cid: Int64
    let title: String
    let ownerMid: Int64
    let pubdate: Int64
}

func javaStringHashCodeSpec(_ text: String) -> Int32 {
    var h: Int32 = 0
    for unit in text.utf16 {
        h = h &* 31 &+ Int32(bitPattern: UInt32(unit))
    }
    return h
}

func resolveHomeHeroCarouselDedupKeySpec(_ video: HomeCategoryVideoRefSpec) -> String {
    let bvid = video.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    if !bvid.isEmpty { return "bvid_\(bvid)" }
    if video.id > 0 { return "id_\(video.id)" }
    if video.aid > 0 { return "aid_\(video.aid)" }
    if video.cid > 0 { return "cid_\(video.cid)" }
    return "fallback_\(video.ownerMid)_\(javaStringHashCodeSpec(video.title))_\(video.pubdate)"
}

func resolveHomeCategoryVideoGridKeySpec(_ video: HomeCategoryVideoRefSpec, duplicateOrdinal: Int) -> String {
    let bvid = video.bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    let primaryId: String
    if !bvid.isEmpty {
        primaryId = bvid
    } else if video.id > 0 {
        let aidOrCid = video.aid > 0 ? video.aid : video.cid
        primaryId = "\(video.id)_\(aidOrCid)"
    } else if video.aid > 0 {
        primaryId = "aid_\(video.aid)"
    } else if video.cid > 0 {
        primaryId = "cid_\(video.cid)"
    } else {
        primaryId = "\(video.ownerMid)_\(javaStringHashCodeSpec(video.title))_\(video.pubdate)"
    }
    return "home_video_\(primaryId)_\(duplicateOrdinal)"
}

func resolveHomeCategoryVideoGridKeysSpec(_ videos: [HomeCategoryVideoRefSpec]) -> [String] {
    var occurrences: [String: Int] = [:]
    return videos.map { video in
        let identity = resolveHomeHeroCarouselDedupKeySpec(video)
        let ordinal = occurrences[identity] ?? 0
        occurrences[identity] = ordinal + 1
        return resolveHomeCategoryVideoGridKeySpec(video, duplicateOrdinal: ordinal)
    }
}

func resolveHomeFeedAlignedRowsSpec(itemCount: Int, columns: Int, dividerIndex: Int? = nil) -> [Range<Int>] {
    if itemCount <= 0 { return [] }
    let safeColumns = max(columns, 1)
    let safeDivider: Int? = {
        guard let d = dividerIndex, d >= 1, d < itemCount else { return nil }
        return d
    }()
    var rows: [Range<Int>] = []
    var rowStart = 0
    while rowStart < itemCount {
        let naturalEnd = min(rowStart + safeColumns, itemCount)
        var rowEndExclusive = naturalEnd
        if let d = safeDivider, d > rowStart, d < naturalEnd {
            rowEndExclusive = d
        }
        rows.append(rowStart..<rowEndExclusive)
        rowStart = rowEndExclusive
    }
    return rows
}

func resolveHomeFeedVideoRangesByLazyKeySpec(_ videoGridKeys: [String]) -> [String: Range<Int>] {
    var out: [String: Range<Int>] = [:]
    for (index, key) in videoGridKeys.enumerated() { out[key] = index..<(index + 1) }
    return out
}

func resolveHomeOldContentGridItemIndexSpec(anchorVideoIndex: Int, itemCount: Int, dividerIndex: Int?, headerItemCount: Int) -> Int? {
    if anchorVideoIndex < 0 || anchorVideoIndex >= itemCount { return nil }
    let dividerBeforeAnchor = dividerIndex != nil && anchorVideoIndex >= dividerIndex!
    return headerItemCount + anchorVideoIndex + (dividerBeforeAnchor ? 1 : 0)
}

func shouldRequestHomeCategoryLoadMoreSpec(totalItems: Int, lastVisibleItemIndex: Int, isLoading: Bool, hasMore: Bool, hasVisibleContent: Bool, preloadItemCount: Int = 4) -> Bool {
    hasVisibleContent && totalItems > 0 && lastVisibleItemIndex >= totalItems - preloadItemCount && !isLoading && hasMore
}

func shouldShowHomeGuestLoginBannerSpec(isRecommendCategory: Bool, isUserLoggedIn: Bool, hasStoredSession: Bool, isSessionRestored: Bool, dismissed: Bool) -> Bool {
    isRecommendCategory && isSessionRestored && !isUserLoggedIn && !hasStoredSession && !dismissed
}