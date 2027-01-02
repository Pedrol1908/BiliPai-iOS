import Foundation

/// 上游 message/InboxViewModel.kt 的 Swift 对照：消息收件箱状态（私信会话列表、未读汇总、IM 菜单项、按账号隔离与已读事件本地扣减）。
struct InboxViewModelSpec: Equatable {
    var accountMid: Int64
    var sessions: [String]
    var feedUnreadCount: Int
    var totalUnreadCount: Int
    var isLoading: Bool
    var error: String?
    var hasMore: Bool
}

func resolveInboxViewModelSpec(accountMid: Int64, sessions: [String], unreadBySession: [String: Int], feedUnread: Int, isLoading: Bool, error: String?) -> InboxViewModelSpec {
    let sessionUnread = sessions.reduce(0) { $0 + max(unreadBySession[$1] ?? 0, 0) }
    let trimmed = error?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return InboxViewModelSpec(accountMid: accountMid, sessions: sessions, feedUnreadCount: max(feedUnread, 0), totalUnreadCount: sessionUnread + max(feedUnread, 0), isLoading: isLoading, error: trimmed.isEmpty ? nil : trimmed, hasMore: false)
}

func resolveInboxTotalUnreadAfterRead(totalUnread: Int, readCount: Int) -> Int { max(totalUnread - max(readCount, 0), 0) }
func shouldResetInboxOnAccountChange(previousMid: Int64, currentMid: Int64) -> Bool { previousMid != currentMid }