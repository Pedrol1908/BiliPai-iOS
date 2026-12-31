import Foundation

/// 上游 CommonListHeaderLayoutPolicy.kt 的 Swift 对照：列表内容是否滚动到顶栏下方。
enum CommonListHeaderLayoutPolicy {
    static func shouldScrollUnderHeader(isHistoryPage: Bool, headerCollapseEnabled: Bool, captureScrollableContent: Bool = false) -> Bool {
        isHistoryPage || headerCollapseEnabled || captureScrollableContent
    }
}
