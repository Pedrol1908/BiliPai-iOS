import Foundation

/// 上游 HomeUnreadBadgeUpdates.kt 的 Swift 对照：首页消息未读角标显示模式（隐藏/圆点/数字）与显示值解析。
enum UnreadBadgeMode: Equatable { case hidden, dot, number }
let HOME_TOP_RIGHT_BADGE_DOT = -1

func resolveDisplayedUnreadBadge(count: Int, mode: UnreadBadgeMode) -> Int {
    switch mode {
    case .hidden: return 0
    case .dot: return count > 0 ? HOME_TOP_RIGHT_BADGE_DOT : 0
    case .number: return count
    }
}