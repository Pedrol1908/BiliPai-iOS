import Foundation

/// 上游 home/components/FeedRefreshDivider.kt 的 Swift 对照：首页刷新分隔条（标题 + 摘要、Miuix 走卡片容器形状、其余圆角容器、老内容容器底色）。
struct FeedRefreshDividerSpec: Equatable {
    var title: String
    var summary: String
    var isMiuixStyle: Bool
    var containerShape: String
    var clickable: Bool
    var usesOldContentDividerContainerColor: Bool = true
}

func resolveFeedRefreshDividerSpec(title: String, summary: String, isMiuixStyle: Bool, onClickAvailable: Bool) -> FeedRefreshDividerSpec {
    FeedRefreshDividerSpec(title: title, summary: summary, isMiuixStyle: isMiuixStyle, containerShape: isMiuixStyle ? "card" : "rounded", clickable: onClickAvailable)
}

func shouldUseMiuixContainerShapeForFeedDivider(_ isMiuixStyle: Bool) -> Bool { isMiuixStyle }