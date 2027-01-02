import Foundation

/// 上游 video/screen/VideoDetailInlineCollapseState.kt 的 Swift 对照：详情内联播放器折叠（120ms 信号空闲超时、评论隐藏暂停播放器开关与松手吸附默认）。
let VIDEO_DETAIL_COLLAPSE_SIGNAL_IDLE_TIMEOUT_MS: Int64 = 120

struct VideoDetailPhonePlayerCollapseSpec: Equatable {
    var hidePausedPlayerForComments: Bool
    var keepCommentRefreshHostDuringScroll: Bool
    var inlinePortraitScrollEnabled: Bool
    var compactInlinePlayerForCommentTab: Bool
    var expandedViewportHeightDp: Float
    var collapsedViewportHeightDp: Float
    var collapseRangePx: Float
    var skipGesturePlayerCollapse: Bool
    var isPlayerCollapsed: Bool
    var snapOnRelease: Bool
}

func resolveVideoDetailPhonePlayerCollapseSpec(hidePausedPlayerForComments: Bool, keepCommentRefreshHostDuringScroll: Bool, inlinePortraitScrollEnabled: Bool, compactInlinePlayerForCommentTab: Bool, expandedViewportHeightDp: Float, collapsedViewportHeightDp: Float, skipGesturePlayerCollapse: Bool, isPlayerCollapsed: Bool, snapOnRelease: Bool = true) -> VideoDetailPhonePlayerCollapseSpec {
    let expanded = max(expandedViewportHeightDp, 0)
    let collapsed = min(max(collapsedViewportHeightDp, 0), expanded)
    return VideoDetailPhonePlayerCollapseSpec(hidePausedPlayerForComments: hidePausedPlayerForComments, keepCommentRefreshHostDuringScroll: keepCommentRefreshHostDuringScroll, inlinePortraitScrollEnabled: inlinePortraitScrollEnabled, compactInlinePlayerForCommentTab: compactInlinePlayerForCommentTab, expandedViewportHeightDp: expanded, collapsedViewportHeightDp: collapsed, collapseRangePx: max(expanded - collapsed, 0), skipGesturePlayerCollapse: skipGesturePlayerCollapse, isPlayerCollapsed: isPlayerCollapsed, snapOnRelease: snapOnRelease)
}

func isVideoDetailCollapseSignalIdle(lastSignalAtMs: Int64, nowMs: Int64) -> Bool {
    nowMs - lastSignalAtMs >= VIDEO_DETAIL_COLLAPSE_SIGNAL_IDLE_TIMEOUT_MS
}