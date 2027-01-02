import Foundation

/// 上游 settings/screen/BlockedListScreen.kt 的 Swift 对照：黑名单页（本地/B 站双来源 Tab 与 UID/等级/疑似注销/会员/认证/粉丝/投稿元信息行拼接）。
enum BlockedListTabSpec: String, Equatable, CaseIterable { case local = "LOCAL", bilibili = "BILIBILI" }

func buildBlockedUpMetaLineSpec(mid: Int64, level: Int?, vipLabel: String, officialTitle: String, follower: Int64?, archiveCount: Int?, isDeleted: Bool) -> String {
    var parts: [String] = ["UID \(mid)"]
    if let level = level { parts.append("LV\(level)") }
    if isDeleted { parts.append("疑似已注销") }
    if !vipLabel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { parts.append(vipLabel) }
    if !officialTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { parts.append(officialTitle) }
    if let follower = follower { parts.append("粉丝 \(follower)") }
    if let archiveCount = archiveCount { parts.append("投稿 \(archiveCount)") }
    return parts.joined(separator: " · ")
}

func resolveBlockedListEmptyState(tab: BlockedListTabSpec, localCount: Int, remoteCount: Int, loading: Bool) -> Bool {
    if loading { return false }
    return tab == .local ? localCount == 0 : remoteCount == 0
}