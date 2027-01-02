import Foundation

/// 上游 video/ui/components/RelatedVideoItem.kt 的 Swift 对照：相关推荐卡片（单列网格与骨架 3 行、按压不缩放且无触感/淡入、共享元素来源路由去除查询、宿主路由限定 video/ 前缀）。
let RELATED_VIDEO_COLUMN_COUNT_SPEC = 1
let RELATED_VIDEO_SKELETON_ROW_COUNT = 3

func resolveRelatedVideoCardPressScaleTargetSpec(isPressed: Bool, transitionEnabled: Bool) -> Float { 1 }
func shouldEnableRelatedVideoCoverCrossfadeSpec(transitionEnabled: Bool) -> Bool { false }
func shouldTriggerRelatedVideoPressHapticSpec(isPressed: Bool, transitionEnabled: Bool) -> Bool { false }

func resolveRelatedVideoSharedElementSourceRouteSpec(_ sourceRoute: String?) -> String {
    let route = sourceRoute?.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? ""
    let trimmed = route.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "video/" : trimmed
}

func resolveRelatedVideoCardHostRouteSpec(entryRoute: String?, displayedBvid: String) -> String {
    let route = entryRoute?.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if route.hasPrefix("video/") {
        let suffix = String(route.dropFirst("video/".count))
        if !suffix.isEmpty { return route }
    }
    return "video/\(displayedBvid.trimmingCharacters(in: .whitespacesAndNewlines))"
}

func chunkRelatedVideosForHomeStyleGridSpec<T>(_ videos: [T]) -> [[T]] {
    if videos.isEmpty { return [] }
    var result: [[T]] = []
    var index = 0
    while index < videos.count {
        result.append(Array(videos[index..<min(index + RELATED_VIDEO_COLUMN_COUNT_SPEC, videos.count)]))
        index += RELATED_VIDEO_COLUMN_COUNT_SPEC
    }
    return result
}