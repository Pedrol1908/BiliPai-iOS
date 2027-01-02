import Foundation

/// 上游 live/components/LiveSendDanmakuSheet.kt 的 Swift 对照：直播弹幕发送底部栏（草稿与表情共享、权限门槛与提示、发送中禁用、表情面板切换、清空与返回处理）。
struct LiveSendDanmakuSheetSpec: Equatable {
    var draftText: String
    var canSend: Bool
    var isSending: Bool
    var showsEmotePanel: Bool
    var permissionPrompt: String?
    var canClear: Bool
}

func resolveLiveSendDanmakuSpec(draftText: String, loggedIn: Bool, canSendDanmaku: Bool, isSending: Bool, showsEmotePanel: Bool) -> LiveSendDanmakuSheetSpec {
    let trimmed = draftText.trimmingCharacters(in: .whitespacesAndNewlines)
    let prompt: String? = !loggedIn ? "登录后可发送弹幕" : (!canSendDanmaku ? "当前无法发送弹幕" : nil)
    return LiveSendDanmakuSheetSpec(draftText: draftText, canSend: !isSending && prompt == nil && !trimmed.isEmpty, isSending: isSending, showsEmotePanel: showsEmotePanel, permissionPrompt: prompt, canClear: !trimmed.isEmpty)
}

func shouldClearLiveDanmakuDraftAfterSuccessfulSend(draft: String, succeeded: Bool) -> String {
    if succeeded { return "" }
    return draft
}
func shouldKeepLiveEmoteDraftSharedWithKeyboard() -> Bool { true }