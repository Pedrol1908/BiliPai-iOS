import Foundation

/// 上游 home/subscription/SubscriptionFeedPage.kt 的 Swift 对照：订阅源页面（8dp 卡片纵向间距、工具栏状态模型、文章内容解析结果模型与网格/双指缩放默认参数）。
let SUBSCRIPTION_FEED_VERTICAL_SPACING_DP: Float = 8

struct SubscriptionFeedRefreshProgressSpec: Equatable {
    var current: Int = 0
    var total: Int = 0
}

struct SubscriptionFeedToolbarStateSpec: Equatable {
    var loading: Bool = false
    var refreshProgress: SubscriptionFeedRefreshProgressSpec? = nil
    var visibleUnreadCount: Int = 0
    var savedNotesCount: Int = 0
}

struct ParsedArticleContentSpec: Equatable {
    let blocks: [String]
    let plainText: String
    let estimatedMinutes: Int
    let parsed: Bool
}

struct SubscriptionFeedGridConfigSpec: Equatable {
    var gridColumns: Int = 1
    var pinchEnabled: Bool = false
    var pinchBoundsLower: Int = 1
    var pinchBoundsUpper: Int = 1
    var pageActive: Bool = true
    var externalToolbarEnabled: Bool = false
}

func isSubscriptionPinchColumnSpec(inBounds: Bool) -> Bool { inBounds }