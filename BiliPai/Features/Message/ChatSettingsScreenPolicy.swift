import Foundation

/// 上游 message/ChatSettingsScreen.kt 的 Swift 对照：聊天设置页（按 talkerId 加载用户与会话控制信息、离开清理会话控制错误、屏蔽/拦截确认弹窗、返回与打开链接）。
struct ChatSettingsScreenSpec: Equatable {
    var talkerId: Int64
    var userName: String
    var isLoadingUser: Bool
    var isLoadingSessionControl: Bool
    var showsBlockConfirm: Bool
    var showsInterceptConfirm: Bool
    var sessionControlError: String?
    var canOpenLinks: Bool = true
}

func resolveChatSettingsScreenSpec(talkerId: Int64, userName: String, loadingUser: Bool, loadingSessionControl: Bool, sessionControlError: String?) -> ChatSettingsScreenSpec {
    let trimmed = sessionControlError?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return ChatSettingsScreenSpec(talkerId: talkerId, userName: userName, isLoadingUser: loadingUser, isLoadingSessionControl: loadingSessionControl, showsBlockConfirm: false, showsInterceptConfirm: false, sessionControlError: trimmed.isEmpty ? nil : trimmed)
}

func resolveChatSettingsReloadKey(talkerId: Int64) -> String { "chat_settings_\(talkerId)" }
func shouldClearSessionControlErrorOnDispose() -> Bool { true }