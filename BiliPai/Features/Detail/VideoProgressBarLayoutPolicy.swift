import Foundation

/// 上游 VideoProgressBarLayoutPolicy.kt 的 Swift 对照：进度条按窗口宽度的分段布局尺寸与预览区高度。
struct VideoProgressBarLayoutPolicy: Equatable {
    let baseHeightWithoutChapterDp: Int
    let baseHeightWithChapterDp: Int
    let draggingContainerHeightDp: Int
    let previewBottomPaddingDp: Int
    let chapterBottomPaddingDp: Int
    let chapterStartPaddingDp: Int
    let chapterIconSizeDp: Int
    let chapterSpacingDp: Int
    let chapterFontSp: Int
    let touchContainerHeightDp: Int
    let trackHeightDp: Float
    let thumbIdleSizeDp: Int
    let thumbDraggingSizeDp: Int
    let thumbIdleOffsetDp: Int
    let thumbDraggingOffsetDp: Int
}

enum VideoProgressBarLayoutPolicyResolver {
    static func resolveVideoProgressBarLayoutPolicy(widthDp: Int) -> VideoProgressBarLayoutPolicy {
        if widthDp >= 1600 {
            return VideoProgressBarLayoutPolicy(baseHeightWithoutChapterDp: 24, baseHeightWithChapterDp: 44, draggingContainerHeightDp: 140, previewBottomPaddingDp: 30, chapterBottomPaddingDp: 6, chapterStartPaddingDp: 20, chapterIconSizeDp: 16, chapterSpacingDp: 8, chapterFontSp: 14, touchContainerHeightDp: 20, trackHeightDp: 2, thumbIdleSizeDp: 14, thumbDraggingSizeDp: 20, thumbIdleOffsetDp: 8, thumbDraggingOffsetDp: 10)
        }
        if widthDp >= 840 {
            return VideoProgressBarLayoutPolicy(baseHeightWithoutChapterDp: 18, baseHeightWithChapterDp: 36, draggingContainerHeightDp: 120, previewBottomPaddingDp: 26, chapterBottomPaddingDp: 5, chapterStartPaddingDp: 16, chapterIconSizeDp: 14, chapterSpacingDp: 6, chapterFontSp: 12, touchContainerHeightDp: 16, trackHeightDp: 2, thumbIdleSizeDp: 12, thumbDraggingSizeDp: 16, thumbIdleOffsetDp: 7, thumbDraggingOffsetDp: 9)
        }
        if widthDp >= 600 {
            return VideoProgressBarLayoutPolicy(baseHeightWithoutChapterDp: 15, baseHeightWithChapterDp: 32, draggingContainerHeightDp: 110, previewBottomPaddingDp: 25, chapterBottomPaddingDp: 4, chapterStartPaddingDp: 14, chapterIconSizeDp: 13, chapterSpacingDp: 5, chapterFontSp: 11, touchContainerHeightDp: 14, trackHeightDp: 2, thumbIdleSizeDp: 11, thumbDraggingSizeDp: 15, thumbIdleOffsetDp: 6, thumbDraggingOffsetDp: 8)
        }
        return VideoProgressBarLayoutPolicy(baseHeightWithoutChapterDp: 12, baseHeightWithChapterDp: 28, draggingContainerHeightDp: 100, previewBottomPaddingDp: 24, chapterBottomPaddingDp: 4, chapterStartPaddingDp: 12, chapterIconSizeDp: 12, chapterSpacingDp: 4, chapterFontSp: 10, touchContainerHeightDp: 12, trackHeightDp: 2, thumbIdleSizeDp: 10, thumbDraggingSizeDp: 14, thumbIdleOffsetDp: 6, thumbDraggingOffsetDp: 8)
    }

    static func resolveVideoProgressPreviewAreaHeightDp(layoutPolicy: VideoProgressBarLayoutPolicy, hasChapter: Bool, previewImageHeightDp: Int?) -> Int {
        let baseHeight = hasChapter ? layoutPolicy.baseHeightWithChapterDp : layoutPolicy.baseHeightWithoutChapterDp
        let existingHeight = max(layoutPolicy.draggingContainerHeightDp - baseHeight, 52)
        let requiredHeight = previewImageHeightDp.map { $0 + layoutPolicy.previewBottomPaddingDp } ?? 0
        return max(existingHeight, requiredHeight)
    }
}