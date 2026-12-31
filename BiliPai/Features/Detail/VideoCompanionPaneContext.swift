import Foundation

/// 上游 VideoCompanionPaneContext.kt 的 Swift 对照：大屏伴随分栏当前播放卡片高亮与连续切普通视频时复用详情宿主判定。
func isCompanionActiveVideoCard(activeBvid: String?, cardBvid: String) -> Bool {
    guard let activeBvid else { return false }
    return !activeBvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && activeBvid == cardBvid
}

func shouldReuseCompanionVideoDetailHost(hasPreviousHost: Bool, previousUsesSpecialEntryMode: Bool, incomingUsesSpecialEntryMode: Bool, incomingHasExplicitLinkSeek: Bool, incomingOpenId: Int64) -> Bool {
    hasPreviousHost && !previousUsesSpecialEntryMode && !incomingUsesSpecialEntryMode && !incomingHasExplicitLinkSeek && incomingOpenId == 0
}