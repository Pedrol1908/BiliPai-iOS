import Foundation

/// 上游 live/components/LiveChatSection.kt 的 Swift 对照：直播聊天区（窗口注册/释放回调布尔、复制弹幕正文需 trim 后非空、复制信息走编码文本与输入栏/点赞按钮显隐）。
struct LiveChatSectionSpec: Equatable {
    var menuWindowActive: Bool
    var canCopyDanmakuText: Bool
    var showsInputBar: Bool
    var showsLikeButton: Bool
    var messageCount: Int
}

func resolveLiveChatSectionSpec(menuWindowRegistered: Bool, latestDanmakuText: String, loggedIn: Bool, messageCount: Int) -> LiveChatSectionSpec {
    let trimmed = latestDanmakuText.trimmingCharacters(in: .whitespacesAndNewlines)
    return LiveChatSectionSpec(menuWindowActive: menuWindowRegistered, canCopyDanmakuText: !trimmed.isEmpty, showsInputBar: true, showsLikeButton: loggedIn, messageCount: max(messageCount, 0))
}

func shouldShowLiveChatMenuWindowEffectSpec(hasCallback: Bool) -> Bool { hasCallback }