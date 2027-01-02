import Foundation

/// 上游 settings/diagnostics/PerformanceHistoryScreen.kt 的 Swift 对照：性能历史对比（基线需同条件/已完成/含当前 scope、优先 video/home scope、条件文案与日期格式）。
struct PerformanceHistoryEntrySpec: Equatable {
    var id: String
    var completed: Bool
    var conditions: String
    var scopes: [String]
    var version: String
    var startedWallMs: Int64
}

func preferredPerformanceHistoryScope(scopes: [String]) -> String {
    scopes.first(where: { $0.hasPrefix("navigation:video/home/") }) ?? "all"
}

func resolvePerformanceHistoryBaselineId(entries: [PerformanceHistoryEntrySpec], currentId: String, currentConditions: String, scope: String) -> String? {
    entries.first(where: { $0.id != currentId && $0.completed && $0.conditions == currentConditions && $0.scopes.contains(scope) })?.id
}

func resolvePerformanceHistoryConditionSummary(device: String, sdk: Int, buildType: String, uiStyle: String, liquidGlass: Bool, panelRates: [Int]) -> String {
    let style: String
    switch uiStyle {
    case "MATERIAL3": style = "MD3"
    case "MIUIX": style = "Miuix"
    default: style = uiStyle
    }
    let display = panelRates.isEmpty ? "面板刷新率未采集" : "面板 \(panelRates.map(String.init).joined(separator: "/")) Hz"
    return "\(device) · Android API \(sdk) · \(buildType)\n\(style) · 玻璃\(liquidGlass ? "开启" : "关闭") · \(display)"
}

func formatPerformanceHistoryCaption(entry: PerformanceHistoryEntrySpec) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "MM-dd HH:mm:ss"
    let date = formatter.string(from: Date(timeIntervalSince1970: Double(entry.startedWallMs) / 1000.0))
    return "\(date) · \(entry.version)\(entry.completed ? "" : " · 检查点")"
}