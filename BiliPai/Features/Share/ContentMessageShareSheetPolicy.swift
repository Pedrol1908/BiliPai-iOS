import Foundation

/// 上游 share/ContentMessageShareSheet.kt 的 Swift 对照：内容分享给消息好友面板（好友列表、搜索过滤、多选、最多选择数、发送与登录门槛）。
struct ContentMessageShareRecipientSpec: Equatable {
    var mid: Int64
    var name: String
    var selected: Bool
}

struct ContentMessageShareSheetSpec: Equatable {
    var visible: Bool
    var recipients: [ContentMessageShareRecipientSpec]
    var selectedCount: Int
    var maxSelection: Int = 10
    var canSend: Bool
    var requiresLogin: Bool
    var errorMessage: String?
}

func resolveContentMessageShareSheetSpec(visible: Bool, recipients: [(mid: Int64, name: String)], selectedMids: Set<Int64>, query: String, loggedIn: Bool, errorMessage: String?) -> ContentMessageShareSheetSpec {
    let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    let filtered = recipients.filter { q.isEmpty || $0.name.lowercased().contains(q) }
    let specs = filtered.map { ContentMessageShareRecipientSpec(mid: $0.mid, name: $0.name, selected: selectedMids.contains($0.mid)) }
    let count = specs.filter { $0.selected }.count
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return ContentMessageShareSheetSpec(visible: visible, recipients: specs, selectedCount: count, canSend: visible && loggedIn && count > 0 && count <= 10 && trimmed.isEmpty, requiresLogin: !loggedIn, errorMessage: trimmed.isEmpty ? nil : trimmed)
}

func resolveContentMessageShareSelection(current: Set<Int64>, tapped mid: Int64, maxSelection: Int = 10) -> Set<Int64> {
    if current.contains(mid) { return current.filter { $0 != mid } }
    if current.count >= maxSelection { return current }
    return current.union([mid])
}