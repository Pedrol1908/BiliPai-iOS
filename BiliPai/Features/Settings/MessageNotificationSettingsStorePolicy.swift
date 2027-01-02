import Foundation

/// 上游 message/notification/MessageNotificationSettingsStore.kt 的 Swift 对照：消息通知设置存储（prefs 名 message_notification_settings、12 个键含旧 msg_center、11 项默认值、一次性旧开关迁移到 5 个细分类并删除旧键、未知模式回退省电）。
let MESSAGE_NOTIFICATION_PREFS_NAME = "message_notification_settings"
let MESSAGE_NOTIFICATION_KEYS_SPEC: [String] = ["enabled", "mode", "resident", "private_msg", "reply", "at_me", "like_me", "system_notice", "msg_center", "dynamic", "live", "foreground_toast"]
let MESSAGE_NOTIFICATION_LEGACY_MSG_CENTER_KEY = "msg_center"
let MESSAGE_NOTIFICATION_LEGACY_MIGRATED_KEYS: [String] = ["private_msg", "reply", "at_me", "like_me", "system_notice"]

enum MessageNotificationModeSpec: String, Equatable {
    case powerSaving = "POWER_SAVING"
    case moreTimely = "MORE_TIMELY"
}

struct MessageNotificationSettingsSpec: Equatable {
    var enabled: Bool = false
    var mode: MessageNotificationModeSpec = .powerSaving
    var residentEnabled: Bool = false
    var notifyPrivateMessages: Bool = true
    var notifyReplies: Bool = true
    var notifyAtMe: Bool = true
    var notifyLikes: Bool = true
    var notifySystemNotices: Bool = true
    var notifyDynamicUpdates: Bool = true
    var notifyLiveAlerts: Bool = true
    var foregroundToastEnabled: Bool = true
}

struct MessageNotificationMigrationSpec: Equatable {
    let valuesToWrite: [String: Bool]
    let removeLegacyKey: Bool
}

func resolveMessageNotificationMigrationSpec(existing: [String: Bool]) -> MessageNotificationMigrationSpec {
    guard let legacyRaw = existing[MESSAGE_NOTIFICATION_LEGACY_MSG_CENTER_KEY] else {
        return MessageNotificationMigrationSpec(valuesToWrite: [:], removeLegacyKey: false)
    }
    let legacyValue = legacyRaw
    var writes: [String: Bool] = [:]
    for key in MESSAGE_NOTIFICATION_LEGACY_MIGRATED_KEYS where existing[key] == nil {
        writes[key] = legacyValue
    }
    return MessageNotificationMigrationSpec(valuesToWrite: writes, removeLegacyKey: true)
}

func resolveMessageNotificationModeSpec(raw: String?) -> MessageNotificationModeSpec {
    if raw == MessageNotificationModeSpec.powerSaving.rawValue { return .powerSaving }
    if raw == MessageNotificationModeSpec.moreTimely.rawValue { return .moreTimely }
    return .powerSaving
}

func resolveMessageNotificationSettingsSpec(_ prefs: [String: Any]) -> MessageNotificationSettingsSpec {
    let defaults = MessageNotificationSettingsSpec()
    var settings = defaults
    settings.enabled = (prefs["enabled"] as? Bool) ?? false
    settings.mode = resolveMessageNotificationModeSpec(raw: prefs["mode"] as? String)
    settings.residentEnabled = (prefs["resident"] as? Bool) ?? false
    settings.notifyPrivateMessages = (prefs["private_msg"] as? Bool) ?? true
    settings.notifyReplies = (prefs["reply"] as? Bool) ?? true
    settings.notifyAtMe = (prefs["at_me"] as? Bool) ?? true
    settings.notifyLikes = (prefs["like_me"] as? Bool) ?? true
    settings.notifySystemNotices = (prefs["system_notice"] as? Bool) ?? true
    settings.notifyDynamicUpdates = (prefs["dynamic"] as? Bool) ?? true
    settings.notifyLiveAlerts = (prefs["live"] as? Bool) ?? true
    settings.foregroundToastEnabled = (prefs["foreground_toast"] as? Bool) ?? true
    return settings
}