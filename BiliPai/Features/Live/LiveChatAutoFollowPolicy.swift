import Foundation

/// 上游 live/components/LiveChatAutoFollow.kt 的 Swift 对照：直播聊天自动跟随门控、手动滚动跟随状态与长消息末尾溢出计算。
let LIVE_CHAT_AUTO_FOLLOW_DELAY_MS: Int64 = 300

struct LiveChatFollowTarget: Equatable {
    let sequence: Int64?
    let count: Int
    let measuredCount: Int
    let viewportEnd: Int
    let scrolling: Bool
    let dragging: Bool
    let canScrollForward: Bool
}

func shouldAutoFollowLiveChat(active: Bool, paused: Bool, followingLatest: Bool, target: LiveChatFollowTarget) -> Bool {
    if !active || paused || !followingLatest { return false }
    if target.count == 0 || target.measuredCount != target.count || target.viewportEnd <= 0 { return false }
    if target.scrolling || target.dragging || !target.canScrollForward { return false }
    return true
}

func resolveLiveChatFollowingLatest(canScrollForward: Bool) -> Bool {
    !canScrollForward
}

func shouldNotifyLiveChatFollowingChange(isScrolling: Bool, isManual: Bool) -> Bool {
    isManual
}

func resolveLiveChatAutoFollowOverflow(lastItemOffset: Int, lastItemSize: Int, viewportEndOffset: Int) -> Int {
    max(lastItemOffset + lastItemSize - viewportEndOffset, 0)
}

func shouldCancelLiveChatAutoFollowAfterDelay(dragging: Bool, scrolling: Bool, latestCount: Int, measuredCount: Int, canScrollForward: Bool) -> Bool {
    dragging || scrolling || latestCount == 0 || measuredCount != latestCount || !canScrollForward
}