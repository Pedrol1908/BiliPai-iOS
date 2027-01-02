import Foundation

/// 上游 video/screen/VideoDetailSessionPolicy.kt 的纯策略部分：播放器边界变化、返回/销毁状态、外部播放队列展示与评论链接路由。
struct VideoDetailRectPx: Equatable {
    var left: Int = 0
    var top: Int = 0
    var right: Int = 0
    var bottom: Int = 0
    var width: Int { max(right - left, 0) }
    var height: Int { max(bottom - top, 0) }
}

let VIDEO_CONTENT_COMMENT_TAB_INDEX = 1

func hasMeaningfulVideoPlayerBoundsChange(oldBounds: VideoDetailRectPx?, newBounds: VideoDetailRectPx?, tolerancePx: Int = 3) -> Bool {
    switch (oldBounds, newBounds) {
    case (nil, nil): return false
    case (nil, _), (_, nil): return true
    case (let old?, let new?):
        return abs(old.left - new.left) > tolerancePx || abs(old.top - new.top) > tolerancePx || abs(old.right - new.right) > tolerancePx || abs(old.bottom - new.bottom) > tolerancePx
    }
}

func shouldHandleVideoDetailDisposeAsNavigationExit(isNavigatingToAudioMode: Bool, isNavigatingToMiniMode: Bool, isMiniModeActive: Bool, isChangingConfigurations: Bool, isNavigatingToVideo: Bool) -> Bool {
    !isNavigatingToAudioMode && !isNavigatingToMiniMode && !isMiniModeActive && !isChangingConfigurations && !isNavigatingToVideo
}

func shouldRestoreVideoDetailOrientationOnDispose(isNavigatingToAudioMode: Bool, isChangingConfigurations: Bool, isNavigatingToVideo: Bool) -> Bool {
    !isNavigatingToAudioMode && !isChangingConfigurations && !isNavigatingToVideo
}

func resolveIsNavigatingToVideoDuringDispose(localNavigatingToVideo: Bool, managerNavigatingToVideo: Bool) -> Bool {
    localNavigatingToVideo || managerNavigatingToVideo
}

func shouldMarkReturningStateOnVideoDetailDispose(shouldHandleAsNavigationExit: Bool) -> Bool {
    shouldHandleAsNavigationExit
}

func shouldClearStaleReturningStateOnVideoDetailEnter(isReturningFromDetail: Bool) -> Bool {
    isReturningFromDetail
}

enum ExternalPlaylistSource: String, Equatable {
    case watchLater = "WATCH_LATER", favorite = "FAVORITE", space = "SPACE", none = "NONE", unknown = "UNKNOWN"
}

func shouldShowExternalPlaylistQueueBarByPolicy(isExternalPlaylist: Bool, externalPlaylistSource: ExternalPlaylistSource, playlistSize: Int) -> Bool {
    let sourceCanShowQueue: Bool
    switch externalPlaylistSource {
    case .watchLater, .favorite, .space: sourceCanShowQueue = true
    case .none, .unknown: sourceCanShowQueue = false
    }
    return isExternalPlaylist && sourceCanShowQueue && playlistSize > 0
}

func shouldShowExternalPlaylistQueueBarOnContentTab(queueAvailable: Bool, selectedTabIndex: Int) -> Bool {
    queueAvailable && selectedTabIndex != VIDEO_CONTENT_COMMENT_TAB_INDEX
}

func resolveExternalPlaylistQueueTitle(_ source: ExternalPlaylistSource) -> String {
    switch source {
    case .watchLater: return "稍后再看"
    case .favorite: return "收藏夹"
    case .space: return "UP主视频"
    case .none, .unknown: return "播放队列"
    }
}

func normalizePlaylistCoverUrlForUi(_ rawUrl: String?) -> String {
    let url = rawUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    if url.isEmpty { return "" }
    if url.hasPrefix("//") { return "https:" + url }
    if url.lowercased().hasPrefix("http://") { return "https://" + String(url.dropFirst(7)) }
    return url
}

func resolveExternalPlaylistQueueListMaxHeightDp(screenHeightDp: Int) -> Int {
    let dynamicHeight = Int((Float(screenHeightDp) * 0.72).rounded())
    return min(max(dynamicHeight, 420), 680)
}

func resolveExternalPlaylistQueueBottomSpacerDp(navigationBarBottomDp: Int) -> Int {
    max(navigationBarBottomDp + 8, 8)
}

enum ExternalPlaylistQueueSheetPresentation: String, Equatable {
    case inlineHaze = "INLINE_HAZE", modal = "MODAL"
}

func resolveExternalPlaylistQueueSheetPresentation(requireRealtimeHaze: Bool) -> ExternalPlaylistQueueSheetPresentation {
    requireRealtimeHaze ? .inlineHaze : .modal
}

func shouldOpenCommentUrlInApp(_ url: String) -> Bool {
    guard let components = URLComponents(string: url), let scheme = components.scheme?.lowercased(), let host = components.host?.lowercased() else { return false }
    if !["http", "https", "bili", "bilibili"].contains(scheme) { return false }
    return host.contains("bilibili.com") || host.contains("b23.tv")
}

enum CommentUrlNavigationTarget: Equatable {
    case video(videoId: String)
    case search(keyword: String)
    case user(mid: Int64)
    case live(roomId: Int64)
    case dynamic(dynamicId: String)
    case none
}

/// 解析评论内的站内链接：BV/av → 视频，搜索链接 → 搜索，space → 用户，live → 直播间。
func resolveCommentUrlNavigationTarget(_ url: String) -> CommentUrlNavigationTarget {
    let normalized = normalizePlaylistCoverUrlForUi(url)
    guard let components = URLComponents(string: normalized), let host = components.host?.lowercased() else { return .none }
    let path = components.path
    if host.contains("b23.tv") { return .none }
    if let range = path.range(of: "BV[0-9A-Za-z]{10}", options: .regularExpression) {
        return .video(videoId: String(path[range]))
    }
    if let range = path.range(of: "av[0-9]+", options: .regularExpression) {
        return .video(videoId: String(path[range]))
    }
    if let search = components.queryItems?.first(where: { $0.name == "keyword" || $0.name == "search" })?.value, !search.isEmpty {
        return .search(keyword: search)
    }
    if let liveId = components.queryItems?.first(where: { $0.name == "room_id" || $0.name == "roomId" })?.value, let room = Int64(liveId), room > 0 {
        return .live(roomId: room)
    }
    if path.contains("/space/") {
        let digits = path.split(separator: "/").last(where: { Int64($0) != nil }) ?? ""
        if let mid = Int64(digits), mid > 0 { return .user(mid: mid) }
    }
    if path.contains("/opus/") || path.contains("/dynamic/") {
        let digits = path.split(separator: "/").last(where: { Int64($0) != nil }) ?? ""
        if !digits.isEmpty { return .dynamic(dynamicId: String(digits)) }
    }
    return .none
}