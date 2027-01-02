import Foundation

/// 上游 video/ui/components/EmotePanelSheet.kt 的 Swift 对照：表情面板底部 Sheet（按包切换、自适应列数、插入草稿、加载/错误重试、选择后保持展开）。
struct EmotePanelSheetSpec: Equatable {
    var packages: [String]
    var selectedPackage: String?
    var isLoading: Bool
    var error: String?
    var columns: Int
    var keepsOpenAfterSelect: Bool = true
    var showsRetry: Bool
}

func resolveEmotePanelSheetSpec(packages: [String], selectedPackage: String?, isLoading: Bool, error: String?, availableWidthDp: Float) -> EmotePanelSheetSpec {
    let trimmedError = error?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let selected = selectedPackage.flatMap { packages.contains($0) ? $0 : nil } ?? packages.first
    let columns = max(Int(max(availableWidthDp, 0) / 56), 1)
    return EmotePanelSheetSpec(packages: packages, selectedPackage: selected, isLoading: isLoading, error: trimmedError.isEmpty ? nil : trimmedError, columns: columns, showsRetry: !trimmedError.isEmpty)
}

func resolveEmoteInsertionText(emoteName: String, emoteId: String) -> String {
    let name = emoteName.trimmingCharacters(in: .whitespacesAndNewlines)
    return name.isEmpty ? "[业务表情]\(emoteId)" : name
}