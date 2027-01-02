import Foundation

/// 上游 share/ShareImagePreviewSheet.kt 的 Swift 对照：分享图片预览面板（分页预览、当前页、保存/分享、预测性返回兼容、外部图片拖拽与文件提供者关闭）。
struct ShareImagePreviewSheetSpec: Equatable {
    var visible: Bool
    var pageCount: Int
    var currentPage: Int
    var canShareAll: Bool
    var canSaveAll: Bool
    var respectsPredictiveBack: Bool = true
    var supportsExternalImageDrag: Bool = true
}

func resolveShareImagePreviewSheetSpec(visible: Bool, pageCount: Int, currentPage: Int, hasFiles: Bool) -> ShareImagePreviewSheetSpec {
    let count = max(pageCount, 0)
    return ShareImagePreviewSheetSpec(visible: visible && count > 0, pageCount: count, currentPage: min(max(currentPage, 0), max(count - 1, 0)), canShareAll: hasFiles && count > 0, canSaveAll: hasFiles && count > 0)
}

func shouldDismissShareImagePreviewOnBack() -> Bool { true }