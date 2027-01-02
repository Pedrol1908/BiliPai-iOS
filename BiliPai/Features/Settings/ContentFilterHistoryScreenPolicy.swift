import Foundation

/// 上游 settings/screen/ContentFilterHistoryScreen.kt 的 Swift 对照：内容过滤历史页（命中记录列表、撤销/清空确认、分组标签、空态与导航栏内边距）。
struct ContentFilterHistoryEntrySpec: Equatable {
    var id: String
    var source: String
    var ruleLabel: String
    var matchedAtMillis: Int64
}

struct ContentFilterHistoryScreenSpec: Equatable {
    var entries: [ContentFilterHistoryEntrySpec]
    var showsEmptyState: Bool
    var canClearAll: Bool
    var canUndoLast: Bool
    var appliesNavigationBarPadding: Bool = true
}

func resolveContentFilterHistoryScreenSpec(entries: [ContentFilterHistoryEntrySpec], isLoading: Bool) -> ContentFilterHistoryScreenSpec {
    ContentFilterHistoryScreenSpec(entries: entries, showsEmptyState: !isLoading && entries.isEmpty, canClearAll: !entries.isEmpty, canUndoLast: !entries.isEmpty)
}

func resolveContentFilterHistoryAfterUndo(entries: [ContentFilterHistoryEntrySpec], removingId: String) -> [ContentFilterHistoryEntrySpec] {
    entries.filter { $0.id != removingId }
}