import Foundation

/// 上游 plugin/bpx/BpxDiagnosticsSheet.kt 的 Swift 对照：BPX 诊断面板（执行记录/日志两 Tab、DEBUG/INFO/WARN/ERROR 级别筛选、86% 屏高上限与 HH:mm:ss.SSS 时间格式）。
struct BpxDiagnosticsSpec: Equatable {
    var selectedTab: Int
    var levelFilter: String?
    var totalLogCount: Int
    var filteredLogCount: Int
    var traceCount: Int
    var maxSheetHeightDp: Float
    var isDryRunning: Bool
    var hasDryRunReport: Bool
    var dryRunError: String?
}

func resolveBpxDiagnosticsSpec(selectedTab: Int, levelFilter: String?, logs: [(level: String, message: String)], traceCount: Int, screenHeightDp: Float, isDryRunning: Bool, dryRunError: String?) -> BpxDiagnosticsSpec {
    let validLevels: Set<String> = ["DEBUG", "INFO", "WARN", "ERROR"]
    let filter = levelFilter.flatMap { validLevels.contains($0) ? $0 : nil }
    let filtered = filter == nil ? logs.count : logs.filter { $0.level == filter }.count
    let error = dryRunError?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return BpxDiagnosticsSpec(selectedTab: selectedTab == 1 ? 1 : 0, levelFilter: filter, totalLogCount: logs.count, filteredLogCount: filtered, traceCount: max(traceCount, 0), maxSheetHeightDp: screenHeightDp * 0.86, isDryRunning: isDryRunning, hasDryRunReport: false, dryRunError: error.isEmpty ? nil : error)
}

func formatBpxDiagnosticsTime(date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "HH:mm:ss.SSS"
    return formatter.string(from: date)
}