import Foundation

/// 上游 message/notification/MessageNotificationSync.kt 的 Swift 对照：消息通知同步决策（关闭时停服务并清空状态、仅常驻无权限时停服务、否则启动前台服务）。
enum MessageNotificationSyncAction: String, Equatable {
    case stopAndClearAll = "STOP_AND_CLEAR_ALL"
    case stopServiceKeepWork = "STOP_SERVICE_KEEP_WORK"
    case startForegroundService = "START_FOREGROUND_SERVICE"
}

struct MessageNotificationSettingsInput: Equatable {
    var enabled: Bool = false
    var residentEnabled: Bool = false
    var canPostNotifications: Bool = false
}

func resolveMessageNotificationSyncAction(_ settings: MessageNotificationSettingsInput) -> MessageNotificationSyncAction {
    if !settings.enabled { return .stopAndClearAll }
    if !settings.residentEnabled || !settings.canPostNotifications { return .stopServiceKeepWork }
    return .startForegroundService
}

func shouldClearMessageNotificationState(_ action: MessageNotificationSyncAction) -> Bool {
    action == .stopAndClearAll
}

func shouldSyncMessageNotificationFromSettingsAction(trigger: String) -> Bool {
    ["settings", "startup", "boot"].contains(trigger.lowercased())
}