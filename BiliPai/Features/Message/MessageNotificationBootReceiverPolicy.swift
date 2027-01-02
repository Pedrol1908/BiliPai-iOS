import Foundation

/// 上游 message/notification/MessageNotificationBootReceiver.kt 的 Swift 对照：开机广播恢复通知（仅 BOOT_COMPLETED；按设置同步并视条件启动常驻服务，异常不崩溃）。
enum MessageNotificationBootAction: String, Equatable {
    case ignore = "IGNORE"
    case syncPeriodicOnly = "SYNC_PERIODIC_ONLY"
    case syncAndStartResident = "SYNC_AND_START_RESIDENT"
}

func resolveMessageNotificationBootAction(action: String?, settings: MessageNotificationSettingsInput) -> MessageNotificationBootAction {
    let isBoot = action?.lowercased() == "android.intent.action.boot_completed"
    if !isBoot { return .ignore }
    if settings.enabled && settings.residentEnabled && settings.canPostNotifications { return .syncAndStartResident }
    return .syncPeriodicOnly
}

func shouldSyncMessageNotificationOnBootFailureStillFinishWork() -> Bool { true }