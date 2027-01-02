import Foundation

/// 上游 video/ui/components/CollectionSubscriptionButton.kt 的 Swift 对照：合集订阅按钮（已订阅/未订阅图标切换、登录门槛、操作中禁用、失败回滚与触感）。
struct CollectionSubscriptionButtonSpec: Equatable {
    var subscribed: Bool
    var iconName: String
    var label: String
    var enabled: Bool
    var busy: Bool
    var requiresLogin: Bool
    var usesHaptic: Bool = true
}

func resolveCollectionSubscriptionButtonSpec(subscribed: Bool, loggedIn: Bool, busy: Bool) -> CollectionSubscriptionButtonSpec {
    CollectionSubscriptionButtonSpec(subscribed: subscribed, iconName: subscribed ? "notifications_active" : "notifications_off", label: subscribed ? "已订阅" : "订阅", enabled: loggedIn && !busy, busy: busy, requiresLogin: !loggedIn)
}

func resolveCollectionSubscriptionOptimisticState(current: Bool) -> Bool { !current }
func shouldRollbackCollectionSubscriptionOnFailure(previous: Bool, succeeded: Bool) -> Bool { !succeeded }