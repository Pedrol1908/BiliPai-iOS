import Foundation

/// 上游 home/HomeFeedGridState.kt 的 Swift 对照：首页网格状态（常规/瀑布两套视口互不迁移、first/last 可见索引、home_video_ 前缀首项 key、首个可见视频锚点按 (y,x) 最小并换算 -y/density、padding 内首项到顶部剩余滚动、可见项 key 集合与视口宽、绑定列与查找重置）。
struct HomeVisibleItemInfoSpec: Equatable {
    let index: Int
    let key: String
    let offsetYPx: Int
    let offsetXPx: Int = 0
}

struct HomeFeedScrollAnchorSpec: Equatable {
    let key: String
    let scrollOffsetDp: Float
    let regularLayout: Bool
    let viewportWidthPx: Int
    let columns: Int
    let density: Float
    let fontScale: Float
}

let HOME_FEED_VIDEO_KEY_PREFIX = "home_video_"

func resolveHomeFeedFirstVisibleVideoKeySpec(firstVisibleItemIndex: Int, visibleItems: [HomeVisibleItemInfoSpec]) -> String? {
    guard let item = visibleItems.first(where: { $0.index == firstVisibleItemIndex }), item.key.hasPrefix(HOME_FEED_VIDEO_KEY_PREFIX) else { return nil }
    return item.key
}

func resolveHomeFeedRemainingScrollToTopPxSpec(visibleItems: [HomeVisibleItemInfoSpec]) -> Int? {
    guard let topItem = visibleItems.first(where: { $0.index == 0 }) else { return nil }
    return max(-topItem.offsetYPx, 0)
}

func resolveHomeFeedVisibleItemViewportYSpec(key: String?, index: Int, visibleItems: [HomeVisibleItemInfoSpec]) -> Int? {
    if let key = key, let keyMatch = visibleItems.first(where: { $0.key == key }) { return keyMatch.offsetYPx }
    return visibleItems.first(where: { $0.index == index })?.offsetYPx
}

func resolveHomeFeedScrollAnchorSpec(visibleItems: [HomeVisibleItemInfoSpec], regularLayout: Bool, viewportWidthPx: Int, columns: Int, density: Float, fontScale: Float) -> HomeFeedScrollAnchorSpec? {
    let videoItems = visibleItems.filter { $0.key.hasPrefix(HOME_FEED_VIDEO_KEY_PREFIX) }
    guard let first = videoItems.min(by: { a, b in
        if a.offsetYPx != b.offsetYPx { return a.offsetYPx < b.offsetYPx }
        return a.offsetXPx < b.offsetXPx
    }) else { return nil }
    let safeDensity = density > 0 ? density : 1
    return HomeFeedScrollAnchorSpec(key: first.key, scrollOffsetDp: -Float(first.offsetYPx) / safeDensity, regularLayout: regularLayout, viewportWidthPx: viewportWidthPx, columns: columns, density: safeDensity, fontScale: fontScale)
}

func resolveHomeFeedVisibleItemKeysSpec(visibleItems: [HomeVisibleItemInfoSpec]) -> Set<String> {
    Set(visibleItems.map { $0.key })
}

func resolveHomeFeedLastVisibleItemIndexSpec(visibleItems: [HomeVisibleItemInfoSpec]) -> Int {
    visibleItems.map { $0.index }.max() ?? -1
}

func resolveHomeFeedActiveLayoutNameSpec(regularLayout: Bool) -> String {
    regularLayout ? "REGULAR" : "WATERFALL"
}

func shouldClearBoundHomeVideoIndexSpec(currentLookupId: Int, clearingLookupId: Int) -> Bool {
    currentLookupId == clearingLookupId
}

func shouldRequestScrollToTopOnNextLayoutSpec(regularLayout: Bool) -> Bool {
    regularLayout
}