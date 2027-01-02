import Foundation

/// 上游 video/ui/components/ReplyMenuContract.kt 的 Swift 对照：评论更多菜单绑定解析（举报始终可用、仅本人可查欺诈、UP/作者判定可置顶）。
struct ReplyMenuCallbacks: Equatable {
    var onReport: (Int64, Int) -> Void
    var onCheckFraud: (Int64) -> Void
    var onToggleTop: (Int64) -> Void
}

struct ResolvedReplyMenuBindings {
    var isPinned: Bool
    var onReportClick: ((Int) -> Void)?
    var onCheckFraudClick: (() -> Void)?
    var canToggleTop: Bool
    var onToggleTopClick: () -> Void
}

struct ReplyMenuInput: Equatable {
    var rpid: Int64
    var authorMid: Int64 = 0
    var isPinnedOrUpAuthor: Bool = false
}

/// 置顶动作：本人可置顶自己的评论，或 UP 主可在自己视频下置顶评论；匿名/无效 mid 不可用。
func shouldShowReplyTopAction(currentMid: Int64, upMid: Int64, item: ReplyMenuInput) -> Bool {
    if item.rpid <= 0 { return false }
    if currentMid <= 0 { return false }
    if item.authorMid == currentMid { return true }
    return currentMid == upMid
}

func resolveReplyMenuBindings(item: ReplyMenuInput, currentMid: Int64, upMid: Int64, pinnedReplyIds: Set<Int64>, callbacks: ReplyMenuCallbacks) -> ResolvedReplyMenuBindings {
    let isPinned = pinnedReplyIds.contains(item.rpid)
    let canCheckFraud = currentMid > 0 && item.authorMid == currentMid
    let canToggleTop = shouldShowReplyTopAction(currentMid: currentMid, upMid: upMid, item: item)
    return ResolvedReplyMenuBindings(
        isPinned: isPinned,
        onReportClick: { reason in callbacks.onReport(item.rpid, reason) },
        onCheckFraudClick: canCheckFraud ? { callbacks.onCheckFraud(item.rpid) } : nil,
        canToggleTop: canToggleTop,
        onToggleTopClick: { callbacks.onToggleTop(item.rpid) }
    )
}