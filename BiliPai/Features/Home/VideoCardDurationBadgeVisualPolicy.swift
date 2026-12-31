import Foundation

/// 上游 VideoCardDurationBadgeVisualPolicy.kt 的 Swift 对照：视频卡片时长角标样式。
struct VideoCardDurationBadgeVisualStyle: Equatable {
    let backgroundAlpha: Float
    let compactMinWidthDp: Float
    let extendedMinWidthDp: Float
}

enum VideoCardDurationBadgeVisualPolicy {
    static func resolveVisualStyle() -> VideoCardDurationBadgeVisualStyle {
        VideoCardDurationBadgeVisualStyle(backgroundAlpha: 0.54, compactMinWidthDp: 40, extendedMinWidthDp: 52)
    }

    static func resolveMinWidthDp(durationText: String, style: VideoCardDurationBadgeVisualStyle = resolveVisualStyle()) -> Float {
        durationText.count >= 7 ? style.extendedMinWidthDp : style.compactMinWidthDp
    }
}
