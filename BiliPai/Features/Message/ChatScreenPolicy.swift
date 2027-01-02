import Foundation

/// 上游 message/ChatScreen.kt 的 Swift 对照：私信聊天页（大视频卡片 16:9 封面比例；输入坞高度 TripleExtraLarge + Small 与垂直内边距 Small、消息列表底部内边距为坞高加两倍内边距再加 Small；小窗播放器停靠底部时的避让高度由小窗高度加外边距再加 Small 得到；账号身份变化时强制回退 ChatUiState(accountIdentity) 并重载；输入草稿按 (talkerId, sessionType, accountIdentity) 键保存；发送成功后文本等于已发文本才清空；RESUMED 且聊天活跃且未打开设置时每 5 秒刷新消息；滚动到底跟随逻辑由 isScrollInProgress 与 canScrollBackward 快照决定；设置与表情面板开关状态）。
let CHAT_SCREEN_SPEC_MESSAGE_LARGE_VIDEO_COVER_ASPECT_RATIO: Float = 16.0 / 9.0
let CHAT_SCREEN_SPEC_INPUT_DOCK_HEIGHT_DP: Float = 56 + 8
let CHAT_SCREEN_SPEC_INPUT_VERTICAL_PADDING_DP: Float = 8
let CHAT_SCREEN_SPEC_MESSAGE_LIST_BOTTOM_PADDING_DP: Float = CHAT_SCREEN_SPEC_INPUT_DOCK_HEIGHT_DP + CHAT_SCREEN_SPEC_INPUT_VERTICAL_PADDING_DP + CHAT_SCREEN_SPEC_INPUT_VERTICAL_PADDING_DP + 8
let CHAT_SCREEN_SPEC_POLLING_INTERVAL_MS: Int64 = 5_000
let CHAT_SCREEN_SPEC_DEFAULT_SHOW_CLOSE_BUTTON = false

struct ChatScreenSpecMiniPlayerLayout: Equatable {
    let miniPlayerHeightDp: Float
    let outerPaddingDp: Float
}

struct ChatScreenSpecInputDraftKey: Hashable {
    let talkerId: Int64
    let sessionType: Int
    let accountIdentity: String
}

struct ChatScreenSpecScrollSnapshot: Equatable {
    let isScrollInProgress: Bool
    let canScrollBackward: Bool
}

func resolveChatScreenSpecMiniPlayerBottomAvoidance(miniPlayerLayout: ChatScreenSpecMiniPlayerLayout?, isMiniMode: Bool) -> Float {
    guard isMiniMode, let layout = miniPlayerLayout else { return 0 }
    return layout.miniPlayerHeightDp + layout.outerPaddingDp + 8
}

func resolveChatScreenSpecMessageListBottomPadding(miniPlayerAvoidanceDp: Float) -> Float {
    CHAT_SCREEN_SPEC_MESSAGE_LIST_BOTTOM_PADDING_DP + max(Float(0), miniPlayerAvoidanceDp)
}

func resolveChatScreenSpecInputDraftKey(talkerId: Int64, sessionType: Int, accountIdentity: String) -> ChatScreenSpecInputDraftKey {
    ChatScreenSpecInputDraftKey(talkerId: talkerId, sessionType: sessionType, accountIdentity: accountIdentity)
}

func shouldAcceptChatScreenSpecRawState(rawAccountIdentity: String, currentAccountIdentity: String) -> Bool {
    rawAccountIdentity == currentAccountIdentity
}

func shouldClearChatScreenSpecInputAfterSend(inputText: String, sentText: String?, hasConsumedSentText: Bool) -> Bool {
    guard !hasConsumedSentText, let sentText = sentText, !sentText.isEmpty else { return false }
    return inputText == sentText
}

func shouldPollChatScreenSpecMessages(chatWorkActive: Bool, isResumed: Bool, showSettings: Bool) -> Bool {
    chatWorkActive && isResumed && !showSettings
}

func resolveChatScreenSpecFollowLatest(previousFollowLatest: Bool, snapshot: ChatScreenSpecScrollSnapshot) -> Bool {
    if snapshot.isScrollInProgress || !snapshot.canScrollBackward { return false }
    return !snapshot.canScrollBackward
}

func shouldShowChatScreenSpecMiniPlayerAvoidance(miniPlayerLayout: ChatScreenSpecMiniPlayerLayout?, isMiniMode: Bool) -> Bool {
    miniPlayerLayout != nil && isMiniMode
}

func resolveChatScreenSpecMessageLargeVideoHeight(widthDp: Float) -> Float {
    guard widthDp.isFinite, widthDp > 0 else { return 0 }
    return widthDp / CHAT_SCREEN_SPEC_MESSAGE_LARGE_VIDEO_COVER_ASPECT_RATIO
}