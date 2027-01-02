import Foundation

/// 上游 video/screen/VideoOnlineCountVisibilityEffect.kt 的 Swift 对照：详情与竖屏页分别持有可见消费者，保留页面的退出不能撤销当前页面的在线人数需求。
struct OnlineCountMediaKey: Equatable {
    var bvid: String
    var cid: Int64
}

func resolveVideoOnlineCountMediaKey(bvid: String, cid: Int64, pageActive: Bool, visualWorkActive: Bool) -> OnlineCountMediaKey? {
    let normalized = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
    if !(pageActive && visualWorkActive) { return nil }
    if normalized.isEmpty || cid <= 0 { return nil }
    return OnlineCountMediaKey(bvid: normalized, cid: cid)
}

/// 只有当前持有者 key 与请求 key 相同时才清除消费者。
func shouldClearOnlineCountConsumer(ownerKey: OnlineCountMediaKey?, requestingKey: OnlineCountMediaKey?) -> Bool {
    ownerKey == requestingKey
}