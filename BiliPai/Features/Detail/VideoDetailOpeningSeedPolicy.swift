import Foundation

/// 上游 video/VideoDetailOpeningSeed.kt 的 Swift 对照：详情开场种子（复用整卡像素但播放器只读封面区域；标题与信息面仅属窗口转场；按 bvid 与点击时间窗口匹配）。
struct VideoDetailOpeningSeedSpec: Equatable {
    var bvid: String
    var coverX: Float
    var coverY: Float
    var coverWidth: Float
    var coverHeight: Float
    var clickNs: Int64?
}

func resolveVideoDetailOpeningSeedSpec(bvid: String, coverX: Float, coverY: Float, coverWidth: Float, coverHeight: Float, clickNs: Int64?) -> VideoDetailOpeningSeedSpec {
    VideoDetailOpeningSeedSpec(bvid: bvid, coverX: max(coverX, 0), coverY: max(coverY, 0), coverWidth: max(coverWidth, 0), coverHeight: max(coverHeight, 0), clickNs: clickNs)
}

func shouldConsumeVideoDetailOpeningSeed(seedBvid: String, targetBvid: String, ageMs: Int64, maxAgeMs: Int64 = 1500) -> Bool {
    seedBvid == targetBvid && !targetBvid.isEmpty && ageMs >= 0 && ageMs <= maxAgeMs
}

func resolvePlayerCoverCropRect(coverX: Float, coverY: Float, coverWidth: Float, coverHeight: Float) -> (x: Float, y: Float, width: Float, height: Float) {
    (max(coverX, 0), max(coverY, 0), max(coverWidth, 0), max(coverHeight, 0))
}

func shouldExposeWholeCardPixelsToPlayer() -> Bool { false }