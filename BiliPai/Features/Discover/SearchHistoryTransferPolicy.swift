import Foundation

/// 上游 search/SearchHistoryTransfer.kt 的 Swift 对照：搜索历史导入导出（复制到剪贴板/从剪贴板读取、合并去重与上限、确认覆盖与无效载荷提示）。
struct SearchHistoryTransferSpec: Equatable {
    var canExport: Bool
    var canImport: Bool
    var historyCount: Int
    var maxEntries: Int = 100
    var showsConfirmDialog: Bool
    var lastError: String?
}

func resolveSearchHistoryTransferSpec(history: [String], clipboardHasText: Bool, maxEntries: Int = 100) -> SearchHistoryTransferSpec {
    SearchHistoryTransferSpec(canExport: !history.isEmpty, canImport: clipboardHasText, historyCount: history.count, maxEntries: max(maxEntries, 1), showsConfirmDialog: false, lastError: nil)
}

func resolveSearchHistoryExportText(history: [String]) -> String { history.joined(separator: "\n") }

func resolveSearchHistoryImport(candidates: [String], existing: [String], maxEntries: Int = 100) -> [String] {
    let cleaned = candidates.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    var seen = Set<String>()
    var merged: [String] = []
    for item in cleaned + existing where seen.insert(item).inserted { merged.append(item) }
    return Array(merged.prefix(max(maxEntries, 1)))
}

func shouldConfirmSearchHistoryImportOverwrite(existingCount: Int) -> Bool { existingCount > 0 }