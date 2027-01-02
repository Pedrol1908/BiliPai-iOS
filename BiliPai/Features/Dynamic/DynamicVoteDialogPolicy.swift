import Foundation

/// 上游 dynamic/components/DynamicVoteDialog.kt 的 Swift 对照：动态投票弹窗（单选/多选选项、选中集合、提交禁用、提交中与错误提示）。
struct DynamicVoteOptionSpec: Equatable {
    var id: Int
    var text: String
    var selected: Bool
}

struct DynamicVoteDialogSpec: Equatable {
    var visible: Bool
    var title: String
    var isMultiSelect: Bool
    var options: [DynamicVoteOptionSpec]
    var canSubmit: Bool
    var isSubmitting: Bool
    var errorMessage: String?
}

func resolveDynamicVoteSelection(currentSelection: Set<Int>, tapped: Int, isMultiSelect: Bool) -> Set<Int> {
    if isMultiSelect {
        var next = currentSelection
        if next.contains(tapped) { next.remove(tapped) } else { next.insert(tapped) }
        return next
    }
    return [tapped]
}

func resolveDynamicVoteDialogSpec(visible: Bool, title: String, isMultiSelect: Bool, options: [(id: Int, text: String)], selectedIds: Set<Int>, isSubmitting: Bool, errorMessage: String?) -> DynamicVoteDialogSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let specs = options.map { DynamicVoteOptionSpec(id: $0.id, text: $0.text, selected: selectedIds.contains($0.id)) }
    return DynamicVoteDialogSpec(visible: visible, title: title, isMultiSelect: isMultiSelect, options: specs, canSubmit: !isSubmitting && !selectedIds.isEmpty, isSubmitting: isSubmitting, errorMessage: trimmed.isEmpty ? nil : trimmed)
}