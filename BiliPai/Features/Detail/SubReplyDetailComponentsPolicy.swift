import Foundation

/// 上游 video/ui/components/SubReplyDetailComponents.kt 的 Swift 对照：楼中楼详情（语义标签、8/0/0/6dp 布局、滚动恢复四动作、相关回复标题与加载更多/预取阈值 2、对话入口三条件）。
let SUB_REPLY_DETAIL_HEADER_TAG = "subreply_detail_header"
let SUB_REPLY_DETAIL_CLOSE_TAG = "subreply_detail_close"
let SUB_REPLY_DETAIL_ROOT_TAG = "subreply_detail_root"
let SUB_REPLY_DETAIL_LIST_TAG = "subreply_detail_reply_list"
let SUB_REPLY_DETAIL_SECTION_TAG = "subreply_detail_section"
let SUB_REPLY_DETAIL_STYLE_TOGGLE_TAG = "subreply_detail_style_toggle"
let SUB_REPLY_DETAIL_SORT_TAG = "subreply_detail_sort"
let SUB_REPLY_DETAIL_CONVERSATION_TAG_PREFIX = "subreply_detail_conversation_"
let SUB_REPLY_DETAIL_ITEM_TAG_PREFIX = "subreply_detail_item_"
let SUB_REPLY_DETAIL_PARTIAL_TAG = "subreply_detail_partial"

struct SubReplyDetailLayoutPolicySpec: Equatable {
    let listBottomPaddingDp: Int
    let headerVerticalPaddingDp: Int
    let sectionVerticalPaddingDp: Int
    let sectionDividerThicknessDp: Int
}

enum SubReplyDetailScrollRestoreActionSpec: Equatable {
    case scrollToTop
    case keepPosition
    case restoreSaved
}

func resolveSubReplyDetailScrollRestoreActionSpec(previousConversationMode: Bool?, currentConversationMode: Bool, hasSavedPosition: Bool, sortChanged: Bool = false) -> SubReplyDetailScrollRestoreActionSpec {
    if sortChanged { return .scrollToTop }
    if previousConversationMode == nil || previousConversationMode == currentConversationMode { return .keepPosition }
    if previousConversationMode == true && !currentConversationMode && hasSavedPosition { return .restoreSaved }
    return .scrollToTop
}

func shouldSaveSubReplyDetailScrollBeforeConversationEnterSpec(previousConversationMode: Bool?, currentConversationMode: Bool) -> Bool {
    previousConversationMode == false && currentConversationMode
}

func resolveSubReplyDetailLayoutPolicySpec() -> SubReplyDetailLayoutPolicySpec {
    SubReplyDetailLayoutPolicySpec(listBottomPaddingDp: 8, headerVerticalPaddingDp: 0, sectionVerticalPaddingDp: 0, sectionDividerThicknessDp: 6)
}

func resolveSubReplyDetailSectionTitleSpec(replyCount: Int, loadedReplyCount: Int, showLoadedReplyCount: Bool = false) -> String {
    let total = max(replyCount, 0)
    let loaded = max(loadedReplyCount, 0)
    if showLoadedReplyCount && total > loaded {
        return "相关回复共\(total)条（已加载\(loaded)条）"
    }
    return "相关回复共\(total)条"
}

func resolveSubReplyConversationSectionTitleSpec(replyCount: Int) -> String {
    "对话共\(max(replyCount, 0))条"
}

func resolveLazyListCanScrollForwardSpec(lastVisibleIndex: Int, lastVisibleEndOffset: Int, totalItemsCount: Int, viewportEndOffset: Int) -> Bool {
    if totalItemsCount <= 0 || lastVisibleIndex < 0 { return false }
    if lastVisibleIndex < totalItemsCount - 1 { return true }
    return lastVisibleEndOffset > viewportEndOffset
}

func shouldLoadMoreSubReplyListSpec(lastVisibleIndex: Int, totalItemsCount: Int, isLoading: Bool, isEnd: Bool, prefetchThreshold: Int = 2) -> Bool {
    if isLoading || isEnd || totalItemsCount <= 0 || lastVisibleIndex < 0 { return false }
    let triggerIndex = max(totalItemsCount - 1 - prefetchThreshold, 0)
    return lastVisibleIndex >= triggerIndex
}

func shouldPrefetchSubRepliesWhenListNotScrollableSpec(isLoading: Bool, isEnd: Bool, canScrollForward: Bool) -> Bool {
    if isLoading || isEnd { return false }
    return !canScrollForward
}

func shouldShowSubReplyManualLoadMoreSpec(isLoading: Bool, isEnd: Bool) -> Bool {
    !(isLoading || isEnd)
}

func resolveSubReplyDetailDisplayCountSpec(rootReplyCount: Int, loadedReplyCount: Int, remoteReplyCount: Int = 0) -> Int {
    max(max(max(rootReplyCount, 0), remoteReplyCount), loadedReplyCount)
}

func shouldShowSubReplyConversationActionSpec(root: Int64, dialog: Int64, parent: Int64) -> Bool {
    root > 0 && dialog > 0 && parent != root
}