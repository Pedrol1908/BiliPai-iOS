import Foundation

/// 上游 live/components/LiveSuperChatSection.kt 的 Swift 对照：直播醒目留言区（卡片 key 组合、倒计时时钟仅非持久且有数据且激活时运行、空态与持久显示）。
func resolveLiveSuperChatItemKey(superChatId: String, uid: Int64, text: String, price: Int) -> String {
    "\(superChatId)_\(uid)_\(text)_\(price)"
}

func shouldTickLiveSuperChatClock(persistent: Bool, itemCount: Int, active: Bool) -> Bool {
    !persistent && itemCount > 0 && active
}

struct LiveSuperChatSectionSpec: Equatable {
    var itemCount: Int
    var showsEmptyState: Bool
    var ticking: Bool
    var persistent: Bool
    var keys: [String]
}

func resolveLiveSuperChatSectionSpec(items: [(superChatId: String, uid: Int64, text: String, price: Int)], persistent: Bool, active: Bool) -> LiveSuperChatSectionSpec {
    let keys = items.map { resolveLiveSuperChatItemKey(superChatId: $0.superChatId, uid: $0.uid, text: $0.text, price: $0.price) }
    return LiveSuperChatSectionSpec(itemCount: items.count, showsEmptyState: items.isEmpty, ticking: shouldTickLiveSuperChatClock(persistent: persistent, itemCount: items.count, active: active), persistent: persistent, keys: keys)
}

func resolveLiveSuperChatRemainingSeconds(expiresAtMs: Int64, nowMs: Int64) -> Int {
    Int(max(expiresAtMs - nowMs, 0) / 1000)
}