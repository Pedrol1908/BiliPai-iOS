import Foundation

/// 上游 comment/CommentDetailViewModel.kt 的 Swift 对照：评论详情 ViewModel（子回复状态经 filteredSubReplies 过滤并联动子回复分页与排序（SubReplySortMode）与页码请求（SubReplyPageRequest）；已点赞/已点踩集合为不可变集合默认空；评论输入可见性、正在回复的评论、草稿状态（CommentComposerDraftState）、发送中标记、风控检查结果各自状态流；举报/风控检查 checkCommentFraud 需 oid>0 与 rpid>0，先取消上次检查任务并清空旧结果，携带 aid=oid、rpid、rootId=reply.root、type 与账号身份请求 checkCommentStatus；发送子回复使用 commentComposerDraftKey、mentionIdsFor 与 resolveCommentReplyMessage，成功后按 shouldApplySentSubReplyResult 与 mergeSentSubReplies 合并并更新远端总数；子回复 UI 状态含不可用楼层标记 hasUnavailableFloor 与总数解析 resolveSubReplyLoadedTotalCount/resolveSubReplyRemoteTotalCount；路由根评论解析 resolveRoutedCommentRootReply）。
struct CommentDetailFraudResultSpec: Equatable {
    let rpid: Int64
    let oid: Int64
    let type: Int
    let message: String
    let status: String
}

func shouldRunCommentFraudCheckSpec(oid: Int64, rpid: Int64) -> Bool {
    oid > 0 && rpid > 0
}

func resolveCommentFraudRequestParamsSpec(oid: Int64, rpid: Int64, rootId: Int64, type: Int) -> String {
    "aid=\(oid)&rpid=\(rpid)&root=\(rootId)&type=\(type)"
}

func shouldCancelPreviousFraudCheckSpec(hasRunningJob: Bool) -> Bool {
    hasRunningJob
}

func resolveLikedCommentsToggleSpec(current: Set<Int64>, rpid: Int64, liked: Bool) -> Set<Int64> {
    if liked { return current.union([rpid]) }
    return current.subtracting([rpid])
}

func shouldToggleCommentHateOnLikeSpec(nowLiked: Bool) -> Bool {
    nowLiked
}

func shouldShowCommentInputSpec(showInput: Bool, isLoggedIn: Bool) -> Bool {
    showInput && isLoggedIn
}

func resolveSubReplySortResetSpec(sortModeChanged: Bool) -> Bool {
    sortModeChanged
}

func shouldApplySentSubReplySpec(sentRootId: Int64, targetRootId: Int64, sessionMatches: Bool) -> Bool {
    sentRootId == targetRootId && sessionMatches
}

func resolveSentSubReplyTotalSpec(baseRemoteTotal: Int, addedCount: Int) -> Int {
    max(baseRemoteTotal, 0) + max(addedCount, 0)
}

func shouldSkipFraudCheckWhileSendingSpec(isSending: Bool) -> Bool {
    isSending
}

func resolveMentionIdsSpec(mentionText: String, resolved: [Int64]) -> [Int64] {
    resolved
}

func shouldClearDraftAfterSendSuccessSpec(success: Bool) -> Bool {
    success
}

func resolveSubReplyPageRequestSpec(rootId: Int64, page: Int, sortMode: String) -> String {
    "\(rootId):\(page):\(sortMode)"
}

func shouldShowUnavailableFloorSpec(hasUnavailableFloor: Bool) -> Bool {
    hasUnavailableFloor
}

func resolveCommentDetailClearDraftsSpec(keys: [String]) -> [String] {
    keys
}

func shouldResetCommentDetailStateOnCloseSpec() -> Bool {
    true
}

func resolveReplyComposerDraftKeySpec(oid: Int64, rootId: Int64, replyId: Int64) -> String {
    "\(oid):\(rootId):\(replyId)"
}

func shouldMergeSentSubRepliesSpec(applied: Bool) -> Bool {
    applied
}

func resolveLoadedSubReplyTotalSpec(remoteTotal: Int, localAdded: Int) -> Int {
    remoteTotal + localAdded
}

func shouldResetSubReplyForSortSpec(sortChanged: Bool) -> Bool {
    sortChanged
}

func resolveLikedCommentsSnapshotSpec(_ set: Set<Int64>) -> [Int64] {
    set.sorted()
}

func shouldGuardCommentFraudByIdentitySpec(hasIdentity: Bool) -> Bool {
    hasIdentity
}

func resolveCommentFraudResultMessageSpec(serverMessage: String, fallback: String) -> String {
    serverMessage.trimmingCharacters(in: .whitespaces).isEmpty ? fallback : serverMessage
}

func shouldUseFilteredSubRepliesSpec() -> Bool {
    true
}

func resolveSubReplyTargetRootSpec(routedRootId: Int64, clickedRootId: Int64) -> Int64 {
    routedRootId > 0 ? routedRootId : clickedRootId
}

func shouldPreserveCommentDetailOnRecomposeSpec() -> Bool {
    true
}
func shouldSendCommentReplyWithRootSpec() -> Bool {
    true
}
func shouldClearFraudResultOnNewCheckSpec() -> Bool {
    true
}
func resolveCommentDetailEmptyLikedSpec() -> [Int64] {
    []
}
func shouldTrackSendingStateSpec() -> Bool {
    true
}
func shouldUseImmutableSetsForReactionsSpec() -> Bool {
    true
}
func shouldRefreshSubRepliesAfterDeleteSpec(deleted: Bool) -> Bool {
    deleted
}
func resolveCommentDetailSortKeysSpec() -> [String] {
    ["HOT", "TIME"]
}
func shouldHandleCommentDetailBackSpec() -> Bool {
    true
}
func shouldEmitCommentDetailErrorSpec(hasError: Bool) -> Bool {
    hasError
}