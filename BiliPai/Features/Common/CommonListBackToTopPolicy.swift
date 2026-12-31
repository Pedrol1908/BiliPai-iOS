import Foundation

/// 上游 CommonListBackToTopPolicy.kt 的 Swift 对照：列表回到顶部按钮显示条件。
enum CommonListBackToTopPolicy {
    static func shouldShowBackToTop(firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int) -> Bool {
        if firstVisibleItemIndex > 1 { return true }
        if firstVisibleItemIndex == 1 { return true }
        return firstVisibleItemScrollOffset >= 600
    }
}
