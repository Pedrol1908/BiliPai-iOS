import Foundation

/// 上游 article/ArticleReadingPositionEffect.kt 的 Swift 对照：文章阅读位置保存/恢复（仅滚动停止、后台或离开时落盘，不记录评论定位入口）。
struct ArticleReadingPositionPolicyPosition: Equatable {
    var firstVisibleItemIndex: Int = 0
    var firstVisibleItemScrollOffset: Int = 0
}

func shouldSaveArticleReadingPosition(isCommentEntry: Bool, isScrollInProgress: Bool, totalItemsCount: Int) -> Bool {
    if isCommentEntry || totalItemsCount <= 0 { return false }
    return !isScrollInProgress
}

/// 初始列表项索引：commentEntry 强制从头开始；否则按 headerCount/blockCount 钳制保存位置。
func resolveArticleReadingListPosition(saved: ArticleReadingPositionPolicyPosition, headerCount: Int, blockCount: Int, commentEntry: Bool) -> ArticleReadingPositionPolicyPosition {
    if commentEntry { return ArticleReadingPositionPolicyPosition() }
    let total = max(headerCount + blockCount, 0)
    if total <= 0 { return ArticleReadingPositionPolicyPosition() }
    let index = min(max(saved.firstVisibleItemIndex, 0), total - 1)
    let offset = max(saved.firstVisibleItemScrollOffset, 0)
    return ArticleReadingPositionPolicyPosition(firstVisibleItemIndex: index, firstVisibleItemScrollOffset: offset)
}

func shouldPersistArticleReadingPositionIfChanged(previous: ArticleReadingPositionPolicyPosition, next: ArticleReadingPositionPolicyPosition) -> Bool {
    previous != next
}

func shouldSaveArticleReadingPositionOnLifecycleEvent(isStopEvent: Bool) -> Bool { isStopEvent }