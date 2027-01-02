import Foundation

/// 上游 search/BottomBarSearchPanel.kt 的 Swift 对照：底栏搜索面板（IME 内边距、打开时聚焦输入并拉起键盘、面板高度约束与提交回调）。
struct BottomBarSearchPanelSpec: Equatable {
    var visible: Bool
    var draftQuery: String
    var autoFocusOnOpen: Bool = true
    var showsKeyboardOnOpen: Bool = true
    var appliesImePadding: Bool = true
    var maxPanelHeightFraction: Float = 0.7
    var canSubmit: Bool
}

func resolveBottomBarSearchPanelSpec(visible: Bool, draftQuery: String, screenHeightDp: Float) -> BottomBarSearchPanelSpec {
    let trimmed = draftQuery.trimmingCharacters(in: .whitespacesAndNewlines)
    return BottomBarSearchPanelSpec(visible: visible, draftQuery: draftQuery, maxPanelHeightFraction: min(max(0.7, 0.3), 1), canSubmit: visible && !trimmed.isEmpty && screenHeightDp > 0)
}

func shouldSubmitBottomBarSearch(query: String) -> Bool { !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }