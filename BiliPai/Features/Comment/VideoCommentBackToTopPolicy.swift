import Foundation

/// 上游 VideoCommentBackToTopPolicy.kt 的 Swift 对照：视频评论区回到顶部按钮显示阈值。
enum VideoCommentBackToTopPolicy {
    static func shouldShowBackToTop(firstVisibleItemIndex: Int, firstVisibleItemScrollOffset: Int) -> Bool {
        if firstVisibleItemIndex > 1 { return true }
        if firstVisibleItemIndex == 1 { return true }
        return firstVisibleItemScrollOffset >= 600
    }
}