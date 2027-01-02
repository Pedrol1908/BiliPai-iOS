import Foundation

/// 上游 dynamic/components/DynamicCommentSheet.kt 的 Swift 对照：动态评论浮层与排序控件（仅选中动态且导航可见时显示浮层、排序控件复用视频评论分段策略、列表项类型 key 与骨架条目）。
let DYNAMIC_COMMENT_ITEM_CONTENT_TYPE = "dynamic_comment_item"

func shouldShowDynamicCommentOverlayWindowSpec(selectedDynamicId: String?, navEntryContentVisible: Bool) -> Bool {
    guard let id = selectedDynamicId, !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
    return navEntryContentVisible
}

struct DynamicCommentSortControlSpecSpec: Equatable {
    var itemWidthDp: Int
    var heightDp: Int
    var indicatorHeightDp: Int
}

func resolveDynamicCommentSortControlSpecSpec(itemCount: Int, sharedItemWidthDp: Int, sharedHeightDp: Int, sharedIndicatorHeightDp: Int) -> DynamicCommentSortControlSpecSpec {
    let count = max(itemCount, 1)
    return DynamicCommentSortControlSpecSpec(itemWidthDp: max(sharedItemWidthDp, 0), heightDp: max(sharedHeightDp, 0), indicatorHeightDp: count > 1 ? max(sharedIndicatorHeightDp, 0) : 0)
}

func dynamicCommentSkeletonItemCountSpec(isLoading: Bool, itemCount: Int, placeholderCount: Int = 4) -> Int {
    isLoading && itemCount == 0 ? max(placeholderCount, 0) : max(itemCount, 0)
}