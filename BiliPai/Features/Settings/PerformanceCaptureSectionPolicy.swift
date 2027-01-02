import Foundation

/// 上游 settings/diagnostics/PerformanceCaptureSection.kt 的 Swift 对照：性能采集设置区（采集/历史/预览三项设置键、历史上限、采集中状态、结束弹窗与清空确认）。
let PERFORMANCE_CAPTURE_SETTING_ID = "diagnostics.performance_capture"
let PERFORMANCE_HISTORY_SETTING_ID = "diagnostics.performance_history"
let PERFORMANCE_PREVIEW_SETTING_ID = "diagnostics.performance_preview"
let PERFORMANCE_HISTORY_LIMIT = 20

struct PerformanceCaptureSectionSpec: Equatable {
    var captureEnabled: Bool
    var isCapturing: Bool
    var historyCount: Int
    var historyLimit: Int = PERFORMANCE_HISTORY_LIMIT
    var showsFinishDialog: Bool
    var canPreview: Bool
    var canClearHistory: Bool
}

func resolvePerformanceCaptureSectionSpec(captureEnabled: Bool, isCapturing: Bool, historyCount: Int, hasPreview: Bool) -> PerformanceCaptureSectionSpec {
    PerformanceCaptureSectionSpec(captureEnabled: captureEnabled, isCapturing: isCapturing, historyCount: min(max(historyCount, 0), PERFORMANCE_HISTORY_LIMIT), showsFinishDialog: isCapturing, canPreview: hasPreview, canClearHistory: historyCount > 0)
}

func shouldConfirmPerformanceHistoryClear(historyCount: Int) -> Bool { historyCount > 0 }