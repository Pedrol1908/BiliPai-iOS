import Foundation

/// 上游 home/components/cards/HorizontalVideoCardFrame.kt 的 Swift 对照：横向视频卡并排几何（封面宽高、16:9 比例、标题行数、卡片内边距与间距、按宽度档切换布局）。
struct HorizontalVideoCardFrameSpec: Equatable {
    var coverWidthDp: Float
    var coverHeightDp: Float
    var titleMaxLines: Int
    var cardPaddingDp: Float = 12
    var columnGapDp: Float = 12
    var coverAspectRatio: Float = 16.0 / 9.0
    var showsSideStats: Bool
}

func resolveHorizontalVideoCardFrameSpec(containerWidthDp: Float, titleMaxLines: Int = 2) -> HorizontalVideoCardFrameSpec {
    let width = max(containerWidthDp, 0)
    let coverWidth = min(max(width * 0.38, 96), 200)
    return HorizontalVideoCardFrameSpec(coverWidthDp: coverWidth, coverHeightDp: coverWidth * 9.0 / 16.0, titleMaxLines: max(titleMaxLines, 1), showsSideStats: width >= 320)
}

func shouldEqualizeHorizontalCardHeights(_ spec: HorizontalVideoCardFrameSpec) -> Bool { true }