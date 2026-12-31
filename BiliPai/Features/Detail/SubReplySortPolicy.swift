import Foundation

/// 上游 video/viewmodel/SubReplySortPolicy.kt 的 Swift 对照：楼中楼排序重置、发送回复插入/合并、发送结果归属与回写状态。
struct SubReplyItem: Equatable {
    let rpid: Int64
    let root: Int64
    let parent: Int64
    let dialog: Int64
    let oid: Int64
    let replyType: Int

    init(rpid: Int64, root: Int64 = 0, parent: Int64 = 0, dialog: Int64 = 0, oid: Int64 = 0, replyType: Int = 0) {
        self.rpid = rpid
        self.root = root
        self.parent = parent
        self.dialog = dialog
        self.oid = oid
        self.replyType = replyType
    }
}

struct SubReplySortState: Equatable {
    var sortMode: SubReplySortMode = .time
    var items: [SubReplyItem] = []
    var baseItems: [SubReplyItem] = []
    var page: Int = 1
    var basePage: Int = 1
    var isEnd: Bool = false
    var baseIsEnd: Bool = false
    var grpcNextOffset: String? = nil
    var baseGrpcNextOffset: String? = nil
    var conversationAnchor: SubReplyItem? = nil
    var targetReplyId: Int64 = 0
    var isLoading: Bool = false
    var isRefreshing: Bool = false
    var error: String? = nil
    var retryRequest: SubReplyPageRequest? = nil
    var visible: Bool = false
    var threadRootId: Int64 = 0
    var rootReply: SubReplyItem? = nil
    var totalCount: Int = 0
}

func resetSubReplyForSort(state: SubReplySortState, mode: SubReplySortMode) -> SubReplySortState {
    var copy = state
    copy.sortMode = mode
    copy.items = []
    copy.baseItems = []
    copy.page = 1
    copy.basePage = 1
    copy.isEnd = false
    copy.baseIsEnd = false
    copy.grpcNextOffset = nil
    copy.baseGrpcNextOffset = nil
    copy.conversationAnchor = nil
    copy.targetReplyId = 0
    copy.isLoading = true
    copy.isRefreshing = false
    copy.error = nil
    copy.retryRequest = nil
    return copy
}

func subReplyHasUnavailableFloor(_ state: SubReplySortState) -> Bool {
    state.rootReply == nil && !state.items.isEmpty
}

func insertSentSubReply(items: [SubReplyItem], reply: SubReplyItem) -> [SubReplyItem] {
    let existingIndex = items.firstIndex { $0.rpid == reply.rpid }
    let insertionIndex = existingIndex ?? items.count
    var result: [SubReplyItem] = []
    result.reserveCapacity(items.count + (existingIndex == nil ? 1 : 0))
    for (index, item) in items.enumerated() {
        if index == insertionIndex { result.append(reply) }
        if item.rpid != reply.rpid { result.append(item) }
    }
    if insertionIndex == items.count { result.append(reply) }
    return result
}

func mergeSentSubReplies(remoteItems: [SubReplyItem], sentReplies: [SubReplyItem]) -> [SubReplyItem] {
    var ids: Set<Int64> = []
    var result: [SubReplyItem] = []
    for item in remoteItems { if ids.insert(item.rpid).inserted { result.append(item) } }
    for item in sentReplies { if ids.insert(item.rpid).inserted { result.append(item) } }
    return result
}

func resolveSentSubReply(reply: SubReplyItem, rootId: Int64, parentId: Int64, target: SubReplyItem?, oid: Int64? = nil, replyType: Int? = nil) -> SubReplyItem {
    let resolvedDialog: Int64
    if reply.dialog > 0 {
        resolvedDialog = reply.dialog
    } else if let target, target.root == rootId, target.parent != rootId, target.dialog > 0 {
        resolvedDialog = target.dialog
    } else {
        resolvedDialog = 0
    }
    return SubReplyItem(rpid: reply.rpid, root: rootId, parent: parentId, dialog: resolvedDialog, oid: oid ?? reply.oid, replyType: replyType ?? reply.replyType)
}

func shouldApplySentSubReplyResult(expectedRootId: Int64, expectedSession: Int64, currentSession: Int64, state: SubReplySortState) -> Bool {
    expectedRootId > 0 && expectedSession == currentSession && state.visible && state.threadRootId == expectedRootId
}

func withSentSubReply(state: SubReplySortState, reply: SubReplyItem, conversationItemsAreFiltered: Bool = true) -> SubReplySortState {
    if !state.visible || state.threadRootId != reply.root { return state }
    let allItems = state.conversationAnchor == nil ? state.items : state.baseItems
    let alreadyLoaded = allItems.contains { $0.rpid == reply.rpid } || state.items.contains { $0.rpid == reply.rpid }
    let updatedBase = insertSentSubReply(items: allItems, reply: reply)
    var copy = state
    if let anchor = state.conversationAnchor {
        let belongs = !conversationItemsAreFiltered || reply.parent == anchor.rpid || (reply.parent != reply.root && state.items.contains { $0.rpid == reply.parent }) || (reply.dialog > 0 && reply.dialog == anchor.dialog)
        if belongs { copy.items = insertSentSubReply(items: state.items, reply: reply) }
    } else {
        copy.items = updatedBase
    }
    copy.baseItems = updatedBase
    if state.rootReply != nil { copy.totalCount = state.totalCount + (alreadyLoaded ? 0 : 1) }
    return copy
}