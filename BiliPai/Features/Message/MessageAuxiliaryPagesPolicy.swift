import Foundation

/// 上游 message/MessageAuxiliaryPages.kt 的 Swift 对照：消息辅助页（settings:/keywords/blacklist/contacts 页标题映射、联系人按 mid 去重合并、每页 50 条 hasMore 规则与默认操作失败文案）。
let MESSAGE_AUX_CONTACTS_PAGE_SIZE = 50

func resolveMessageAuxPageTitleSpec(_ page: String) -> String {
    if page == "keywords" { return "消息屏蔽词" }
    if page == "blacklist" { return "黑名单" }
    if page.hasPrefix("contacts") { return "通讯录" }
    return "消息设置"
}

func resolveMessageAuxContactsKindSpec(_ page: String) -> String {
    if page == "blacklist" { return "blacklist" }
    let value = page.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false).dropFirst().first.map(String.init) ?? ""
    return value.isEmpty ? "following" : value
}

func mergeMessageAuxUsersSpec(existing: [(mid: Int64, name: String)], incoming: [(mid: Int64, name: String)], page: Int) -> [(mid: Int64, name: String)] {
    let source = page == 1 ? incoming : existing + incoming
    var seen = Set<Int64>()
    var merged: [(mid: Int64, name: String)] = []
    for user in source where seen.insert(user.mid).inserted { merged.append(user) }
    return merged
}

func resolveMessageAuxHasMoreSpec(incomingCount: Int, page: Int, previousMergedCount: Int, mergedCount: Int) -> Bool {
    incomingCount >= MESSAGE_AUX_CONTACTS_PAGE_SIZE && (page == 1 || mergedCount > previousMergedCount)
}

func resolveMessageAuxErrorTextSpec(message: String?) -> String {
    let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return trimmed.isEmpty ? "操作失败" : trimmed
}