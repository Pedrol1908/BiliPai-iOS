import Foundation

/// 上游 live/LiveRoomChat.kt 的 Swift 对照：直播间聊天区状态（消息/醒目留言双列表、标签选中、关注状态、收起、垂直优先横向翻页）。
struct LiveRoomChatSpec: Equatable {
    var selectedTab: Int
    var following: Bool
    var collapsed: Bool
    var tabCount: Int = 2
    var usesVerticalPriorityPager: Bool = true
    var hasMessages: Bool
    var hasSuperChats: Bool
}

func resolveLiveRoomChatSpec(selectedTab: Int, following: Bool, collapsed: Bool, messageCount: Int, superChatCount: Int) -> LiveRoomChatSpec {
    LiveRoomChatSpec(selectedTab: min(max(selectedTab, 0), 1), following: following, collapsed: collapsed, hasMessages: messageCount > 0, hasSuperChats: superChatCount > 0)
}

func shouldUseVerticalPriorityHorizontalPagerForLiveChat() -> Bool { true }
func shouldCollapseLiveChatOnTap(collapsed: Bool) -> Bool { !collapsed }