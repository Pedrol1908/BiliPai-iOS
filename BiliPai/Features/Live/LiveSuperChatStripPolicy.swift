import Foundation

/// 上游 live/components/LiveSuperChatStrip.kt 的 Swift 对照：醒目留言横条（最近若干条、按过期时间移除、横向滚动、点击定位与未读计数）。
struct LiveSuperChatStripItemSpec: Equatable {
    var id: String
    var userName: String
    var amount: Int
    var text: String
    var expiresAtMillis: Int64
}

struct LiveSuperChatStripSpec: Equatable {
    var visible: Bool
    var items: [LiveSuperChatStripItemSpec]
    var unreadCount: Int
    var maxVisibleItems: Int = 6
}

func resolveLiveSuperChatStripSpec(items: [LiveSuperChatStripItemSpec], nowMs: Int64, displayLimit: Int = 6) -> LiveSuperChatStripSpec {
    let alive = items.filter { $0.expiresAtMillis > nowMs }.sorted { $0.amount > $1.amount }
    let visible = Array(alive.prefix(max(displayLimit, 1)))
    return LiveSuperChatStripSpec(visible: !visible.isEmpty, items: visible, unreadCount: max(alive.count - visible.count, 0), maxVisibleItems: max(displayLimit, 1))
}

func shouldRemoveExpiredLiveSuperChat(expiresAtMillis: Int64, nowMs: Int64) -> Bool { expiresAtMillis <= nowMs }