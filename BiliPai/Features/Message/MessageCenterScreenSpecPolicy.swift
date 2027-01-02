import Foundation

/// 上游 message/MessageCenterScreen.kt 的 Swift 对照：消息中心导航壳（Inbox/Conversation 两类 NavKey、账号身份变化重建回栈、竖向分区恒为 1、紧凑高度或桌面式姿态横向分区压到 1 走单栏、单栏可开独立会话窗口而双栏复用详情栏、有会话时回调可见性并在 dispose 复位）。
struct MessageConversationKeySpec: Equatable, Hashable {
    let talkerId: Int64
    let sessionType: Int
    let userName: String
}

enum MessageNavEntrySpec: Equatable, Hashable {
    case inbox
    case conversation(MessageConversationKeySpec)
}

struct MessageCenterPaneDirectiveSpec: Equatable {
    let maxHorizontalPartitions: Int
    let maxVerticalPartitions: Int
    var singlePane: Bool { maxHorizontalPartitions == 1 }
}

func resolveMessageCenterDirectiveSpec(windowMaxHorizontalPartitions: Int, compactHeight: Bool, isTabletopPosture: Bool) -> MessageCenterPaneDirectiveSpec {
    let horizontal = (compactHeight || isTabletopPosture) ? 1 : windowMaxHorizontalPartitions
    return MessageCenterPaneDirectiveSpec(maxHorizontalPartitions: max(horizontal, 1), maxVerticalPartitions: 1)
}

func resolveMessageCenterBackStackCloseSpec(_ stack: [MessageNavEntrySpec]) -> [MessageNavEntrySpec] {
    guard let last = stack.last, case .conversation = last else { return stack }
    return Array(stack.dropLast())
}

func doesMessageCenterShowConversationSpec(_ stack: [MessageNavEntrySpec]) -> Bool {
    if case .conversation = stack.last { return true }
    return false
}

func resolveMessageCenterConversationVisibilityOnDisposeSpec() -> Bool {
    false
}

func resolveMessageCenterDisposeVisibilityTextSpec() -> String {
    "false"
}

func shouldReuseDetailPaneForConversationSpec(directive: MessageCenterPaneDirectiveSpec) -> Bool {
    !directive.singlePane
}

func shouldOpenSeparateConversationWindowSpec(directive: MessageCenterPaneDirectiveSpec) -> Bool {
    directive.singlePane
}