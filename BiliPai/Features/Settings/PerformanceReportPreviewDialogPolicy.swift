import Foundation

/// 上游 settings/diagnostics/PerformanceReportPreviewDialog.kt 的 Swift 对照：性能报告预览弹窗（内容区滚动、标题与操作区由共用弹窗保留、复制/分享入口）。
let PERFORMANCE_PREVIEW_TITLE = "性能报告预览"

struct PerformanceReportPreviewDialogSpec: Equatable {
    var title: String = PERFORMANCE_PREVIEW_TITLE
    var contentScrolls: Bool = true
    var titleAndActionsOwnedBySharedDialog: Bool = true
    var shareEnabled: Bool = true
    var copyEnabled: Bool = true
    var layoutAdaptsGlassAndMaterial: Bool = true
}

func resolvePerformanceReportPreviewDialogSpec() -> PerformanceReportPreviewDialogSpec { PerformanceReportPreviewDialogSpec() }

func resolvePerformanceReportPreviewClipboardText(rawReport: String) -> String {
    let trimmed = rawReport.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? PERFORMANCE_PREVIEW_TITLE : trimmed
}

func shouldDismissPerformanceReportPreviewOnCopy() -> Bool { false }