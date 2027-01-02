import Foundation

/// 上游 video/viewmodel/VideoCommentViewModel.kt 的 Swift 对照：评论 ViewModel 纯策略（评论 type=1、最热 api 3/最新 api 2 与未知回退、20 每页楼中楼、主题键有效性、三类结果应用门控、根回复路由查找与状态默认值/根部解析）。
let VIDEO_COMMENT_TYPE = 1
let SUB_REPLY_PAGE_SIZE = 20

struct CommentSortModeSpec: Equatable {
    let apiMode: Int
    let label: String
    static let hot = CommentSortModeSpec(apiMode: 3, label: "最热")
    static let newest = CommentSortModeSpec(apiMode: 2, label: "最新")
}

func resolveCommentSortModeFromApiModeSpec(_ mode: Int) -> CommentSortModeSpec {
    if mode == 3 { return .hot }
    if mode == 2 { return .newest }
    return .hot
}

struct CommentSubjectKeySpec: Equatable {
    let oid: Int64
    var type: Int = VIDEO_COMMENT_TYPE
    var isValid: Bool { oid > 0 && type > 0 }
}

struct CommentUiStateDefaultsSpec: Equatable {
    var replyCount: Int = 0
    var replyCountIsAuthoritative: Bool = false
    var isRepliesLoading: Bool = false
    var isRepliesRefreshing: Bool = false
    var commentReadBlocked: Bool = false
    var isRepliesEnd: Bool = false
    var nextPage: Int = 1
    var sortMode: CommentSortModeSpec = .hot
    var upMid: Int64 = 0
    var isSending: Bool = false
    var currentMid: Int64 = 0
    var rootInputHint: String = "进来唠会嗑呗~"
    var childInputHint: String = "回复一下吧~"
    var canInputComment: Bool = true
    var showUpFlag: Bool = false
    var isDetectingFraud: Bool = false
    var fraudDetectRpid: Int64 = 0
}

struct SubReplyUiStateDefaultsSpec: Equatable {
    var sortMode: String = "TIME"
    var visible: Bool = false
    var totalCount: Int = 0
    var isLoading: Bool = false
    var page: Int = 1
    var isRefreshing: Bool = false
    var basePage: Int = 1
    var isEnd: Bool = false
    var baseIsEnd: Bool = false
    var upMid: Int64 = 0
    var targetReplyId: Int64 = 0
}

struct CommentThreadRootSpec: Equatable {
    let rootReplyRpid: Int64?
    let itemRootIds: [Int64]
    let baseItemRootIds: [Int64]
}

func resolveCommentThreadRootIdSpec(_ spec: CommentThreadRootSpec) -> Int64 {
    if let root = spec.rootReplyRpid, root > 0 { return root }
    if let itemRoot = spec.itemRootIds.first(where: { $0 > 0 }) { return itemRoot }
    if let baseRoot = spec.baseItemRootIds.first(where: { $0 > 0 }) { return baseRoot }
    return 0
}

func shouldApplyCommentSubjectResultSpec(expectedSubject: CommentSubjectKeySpec, currentSubject: CommentSubjectKeySpec) -> Bool {
    expectedSubject.isValid && expectedSubject == currentSubject
}

func shouldApplySubReplyResultSpec(expectedSubject: CommentSubjectKeySpec, expectedRootId: Int64, currentSubject: CommentSubjectKeySpec, activeRootId: Int64?, conversationActive: Bool) -> Bool {
    shouldApplyCommentSubjectResultSpec(expectedSubject: expectedSubject, currentSubject: currentSubject) && expectedRootId > 0 && activeRootId == expectedRootId && !conversationActive
}

func shouldApplyConversationReplyResultSpec(expectedSubject: CommentSubjectKeySpec, expectedRootId: Int64, expectedDialogId: Int64, currentSubject: CommentSubjectKeySpec, activeRootId: Int64?, activeDialogId: Int64?) -> Bool {
    shouldApplyCommentSubjectResultSpec(expectedSubject: expectedSubject, currentSubject: currentSubject) && expectedRootId > 0 && expectedDialogId > 0 && activeRootId == expectedRootId && activeDialogId == expectedDialogId
}

func resolveRoutedCommentRootReplyRpidSpec(loadedRpids: [Int64], remoteRootRpid: Int64?, rootReplyId: Int64) -> Int64? {
    if rootReplyId <= 0 { return nil }
    if loadedRpids.contains(rootReplyId) { return rootReplyId }
    if remoteRootRpid == rootReplyId { return rootReplyId }
    return nil
}

func shouldStartRoutedSubReplyOpenSpec(rootReplyId: Int64, currentAid: Int64) -> Bool {
    rootReplyId > 0 && currentAid > 0
}

struct FullCommentSearchUiStateSpec: Equatable {
    var isLoading: Bool = false
    var loadedCount: Int = 0
    var totalCount: Int = 0
    var isReady: Bool = false
    var error: String? = nil
    var isComplete: Bool = false
}