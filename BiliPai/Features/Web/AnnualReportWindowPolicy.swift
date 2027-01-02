import Foundation

/// 上游 web/AnnualReportWindow.kt 的 Swift 对照：年度报告子窗口（返回回调拦截、进度条、加载错误提示、渲染进程丢失关闭与生命周期暂停）。
struct AnnualReportWindowSpec: Equatable {
    var title: String = "年度报告"
    var isLoading: Bool
    var progressFraction: Float
    var errorMessage: String?
    var canGoBack: Bool
    var rendererGone: Bool
    var interceptsBack: Bool = true
}

func resolveAnnualReportWindowSpec(isLoading: Bool, progress: Int, errorMessage: String?, canGoBack: Bool, rendererGone: Bool) -> AnnualReportWindowSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return AnnualReportWindowSpec(isLoading: isLoading, progressFraction: min(max(Float(progress) / 100, 0), 1), errorMessage: trimmed.isEmpty ? nil : trimmed, canGoBack: canGoBack, rendererGone: rendererGone)
}

func shouldCloseAnnualReportWindowOnRendererGone(rendererGone: Bool) -> Bool { rendererGone }
func shouldConsumeAnnualReportBackNavigation(canGoBack: Bool) -> Bool { canGoBack }