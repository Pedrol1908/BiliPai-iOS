import Foundation

/// 上游 home/HomeFeedGrid.kt 的 Swift 对照：首页网格契约（常规/瀑布共享 header 跨列与逐卡身份、网格 item key/contentType/fullLine 与按数量 items、视频卡修饰 enabled=true/dissolveReflowEnabled=false/dissolveReflowActive=false、溶散重排 240ms tween 与即时 snap）。
let HOME_DISSOLVE_PLACEMENT_DURATION_MS = 240
let HOME_FEED_GRID_SUPPORTS_FULL_LINE = true
let HOME_FEED_GRID_SUPPORTS_ITEMS_COUNT = true
let HOME_FEED_GRID_SHARES_HEADER_SPAN = true

struct HomeFeedVideoItemModifierDefaultsSpec: Equatable {
    var enabled: Bool = true
    var dissolveReflowEnabled: Bool = false
    var dissolveReflowActive: Bool = false
}

func resolveHomeFeedPlacementAnimationNameSpec(enabled: Bool, dissolveReflowEnabled: Bool, dissolveReflowActive: Bool) -> String {
    if !enabled { return "NONE" }
    if dissolveReflowEnabled && dissolveReflowActive { return "TWEEN_240" }
    return "SNAP"
}

func resolveHomeFeedGridLayoutKindSpec(regularLayout: Bool) -> String {
    regularLayout ? "REGULAR_GRID" : "STAGGERED_WATERFALL"
}