import Foundation

/// 上游 audio/bgm/BgmDetailScreen.kt 的 Swift 对照：BGM 详情页（参数 musicId/aid/cid/showVideos 与返回、查看视频、视频点击、用户点击、评论点击（aid/root/type）、外链点击、登录回调；ViewModel 评论器按 key bgm-comments-{musicId} 独立；进入按 musicId+aid+cid+showVideos 初始化；详情信息为空时以 musicComment 作为评判；评论初始化条件：非加载中且非 showVideos 且 info.oid>0 且 flowAttr.noComment 不为 true，评论类型由 resolveBgmCommentType 解析并带期望回复数；消息流用 bulletinController 弹提示，发送错误事件用长时 AppStatusPill；表情包在首次打开发布器时懒加载；草稿会话推进（composerDrafts.sessionId/completedSessionId）；支持复制、系统分享（Intent.ACTION_SEND + MediaStore）、SelectionContainer、图片预览 ImagePreviewDialog、ElegantVideoCard 关联视频网格与评论面板；曲目状态含 loading/error/detail；登录门控由 TokenManager）。
let BGM_DETAIL_COMMENT_VM_KEY_PREFIX = "bgm-comments-"

struct BgmDetailInputSpec: Equatable {
    var musicId: String = ""
    var aid: Int64 = 0
    var cid: Int64 = 0
    var showVideos: Bool = false
}

func resolveBgmCommentViewModelKeySpec(musicId: String) -> String {
    BGM_DETAIL_COMMENT_VM_KEY_PREFIX + musicId
}

func resolveBgmInitKeySpec(musicId: String, aid: Int64, cid: Int64, showVideos: Bool) -> String {
    "\(musicId)|\(aid)|\(cid)|\(showVideos)"
}

func shouldInitBgmCommentsSpec(loading: Bool, showVideos: Bool, oid: Int64, noComment: Bool) -> Bool {
    !loading && !showVideos && oid > 0 && !noComment
}

func shouldInitBgmCommentsWithoutInfoSpec(hasInfo: Bool) -> Bool {
    hasInfo
}

func resolveBgmCommentTypeSpec(flowNoComment: Bool, oid: Int64) -> Int {
    flowNoComment || oid <= 0 ? 0 : 1
}

func shouldLoadBgmEmotePackagesSpec(composerOpen: Bool, packagesEmpty: Bool) -> Bool {
    composerOpen && packagesEmpty
}

func shouldShowBgmComposeBarSpec(canComment: Bool) -> Bool {
    canComment
}

func shouldShareBgmSpec(hasTitle: Bool) -> Bool {
    hasTitle
}

func resolveBgmSharePlainTextSpec(title: String, musicId: String) -> String {
    title.trimmingCharacters(in: .whitespaces).isEmpty ? musicId : title + " " + musicId
}

func shouldShowBgmVideoGridSpec(hasVideos: Bool) -> Bool {
    hasVideos
}

func shouldUseBgmCommentLongDurationToastSpec() -> Bool {
    true
}

func shouldGateBgmLikeActionOnLoginSpec(isLoggedIn: Bool) -> Bool {
    !isLoggedIn
}

func resolveBgmMessagesChannelSpec() -> String {
    "viewModel.messages"
}

func shouldStartBgmComposerSessionSpec(composerOpen: Bool, sessionId: String?) -> Bool {
    composerOpen && sessionId == nil
}

func shouldFinishBgmComposerSessionSpec(draftCompleted: Bool) -> Bool {
    draftCompleted
}

func shouldCopyBgmLyricOrTextSpec(hasText: Bool) -> Bool {
    hasText
}

func shouldShowBgmErrorSpec(error: String?, hasDetail: Bool) -> Bool {
    error != nil && !hasDetail
}

func resolveBgmDetailTabKeysSpec() -> [String] {
    ["DETAIL", "VIDEOS", "COMMENTS"]
}

func shouldRefreshBgmCommentsOnRevisionSpec(revisionChanged: Bool) -> Bool {
    revisionChanged
}

func shouldWrapBgmTextSelectionSpec() -> Bool {
    true
}

func shouldOpenBgmImagePreviewSpec(imageCount: Int) -> Bool {
    imageCount > 0
}

func shouldShowBgmZeroCommentsSpec(commentCount: Int) -> Bool {
    commentCount == 0
}

func resolveBgmDetailTitleResourceSpec() -> String {
    "w7_music_detail_title"
}

func shouldObserveBgmCommentsStateSpec() -> Bool {
    true
}

func shouldResetBgmComposerOnMusicChangeSpec(musicChanged: Bool) -> Bool {
    musicChanged
}