import Foundation

/// 上游 video/screen/VideoDetailEntryReveal.kt 的 Swift 对照：详情入场展开时长（常规 150ms 短动效档、降低动效 100ms；高度重定向从上次可见高度起步）。
let VIDEO_DETAIL_ENTRY_REVEAL_DURATION_MS: Int64 = 150
let VIDEO_DETAIL_REDUCED_REVEAL_DURATION_MS: Int64 = 100

struct VideoDetailEntryRevealSpec: Equatable {
    var bvid: String
    var targetHeightDp: Float
    var startHeightDp: Float
    var durationMillis: Int64
    var animates: Bool
}

func resolveVideoDetailEntryRevealSpec(bvid: String, targetHeightDp: Float, lastVisibleHeightDp: Float?, componentMotionEnabled: Bool, reduceMotion: Bool) -> VideoDetailEntryRevealSpec {
    let animates = componentMotionEnabled && !reduceMotion
    return VideoDetailEntryRevealSpec(bvid: bvid, targetHeightDp: max(targetHeightDp, 0), startHeightDp: max(lastVisibleHeightDp ?? targetHeightDp, 0), durationMillis: animates ? VIDEO_DETAIL_ENTRY_REVEAL_DURATION_MS : VIDEO_DETAIL_REDUCED_REVEAL_DURATION_MS, animates: animates)
}

func shouldRetargetVideoDetailRevealHeight(previousBvid: String, currentBvid: String, targetHeightChanged: Bool) -> Bool {
    previousBvid != currentBvid || targetHeightChanged
}