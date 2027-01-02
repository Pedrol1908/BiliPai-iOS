import Foundation

/// 上游 message/ChatEmotePanel.kt 的 Swift 对照：聊天表情面板（固定 260dp 高、网格随宽度调列、加载/错误重试、选中后保留面板连续输入）。
struct ChatEmotePanelSpec: Equatable {
    var panelHeightDp: Float = 260
    var selectedPackageId: Int?
    var isLoading: Bool
    var error: String?
    var keepsPanelOpenAfterChoose: Bool = true
    var showsRetryOnError: Bool = true
}

func resolveChatEmoteSelectedPackageId(packages: [Int], selectedId: Int?) -> Int? {
    if let selectedId = selectedId, packages.contains(selectedId) { return selectedId }
    return packages.first
}

func resolveChatEmotePanelSpec(packages: [Int], selectedId: Int?, loading: Bool, error: String?) -> ChatEmotePanelSpec {
    ChatEmotePanelSpec(selectedPackageId: resolveChatEmoteSelectedPackageId(packages: packages, selectedId: selectedId), isLoading: loading, error: error)
}

func resolveChatEmoteGridColumns(availableWidthDp: Float, minCellWidthDp: Float = 56) -> Int {
    max(Int(max(availableWidthDp, 0) / max(minCellWidthDp, 1)), 1)
}