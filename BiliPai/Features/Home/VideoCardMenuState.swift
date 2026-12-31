import Foundation

/// 上游 VideoCardMenuState.kt 的 Swift 对照：卡片菜单与 AI 总结弹层状态。
final class VideoCardMenuState {
    let offset: CGPoint
    let fromOverflowButton: Bool
    var expanded: Bool

    init(offset: CGPoint, fromOverflowButton: Bool) {
        self.offset = offset
        self.fromOverflowButton = fromOverflowButton
        self.expanded = true
    }
}

final class VideoCardAiSummaryState {
    var visible: Bool = true
    var loading: Bool = true
    var data: Any? = nil
    var error: String? = nil
}