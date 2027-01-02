import Foundation

/// 上游 video/ui/components/VideoCommentFloatingHeader.kt 的 Swift 对照：普通视频与番剧共用评论操作栏（标题与排序换行、文本随滚动折叠、排序控件不跟随）。
struct VideoCommentFloatingHeaderSpec: Equatable {
    var count: Int
    var sortMode: CommentSortMode
    var liquidGlassEnabled: Bool
    var compactTitleTypography: Bool
    var titleCollapseProgress: Float
    var titleAlpha: Float
    var titleTranslationYDp: Float
    var sortControlUnaffectedByCollapse: Bool = true
    var hostMeasuresFullHeight: Bool = true
}

func resolveVideoCommentFloatingHeaderSpec(count: Int, sortMode: CommentSortMode, liquidGlassEnabled: Bool, compactTitleTypography: Bool, titleCollapseProgress: Float) -> VideoCommentFloatingHeaderSpec {
    let progress = min(max(titleCollapseProgress, 0), 1)
    return VideoCommentFloatingHeaderSpec(count: max(count, 0), sortMode: sortMode, liquidGlassEnabled: liquidGlassEnabled, compactTitleTypography: compactTitleTypography, titleCollapseProgress: progress, titleAlpha: 1 - progress, titleTranslationYDp: -12 * progress)
}

func resolveVideoCommentHeaderTitleText(count: Int) -> String { "评论 \(max(count, 0))" }
func shouldCollapseVideoCommentSortControl(progress: Float) -> Bool { false }