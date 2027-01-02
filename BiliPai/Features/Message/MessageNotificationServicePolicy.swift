import Foundation

/// 上游 message/notification/MessageNotificationService.kt 的 Swift 对照：消息通知常驻服务（通知 5100/停止动作、前台启动失败回退 START_NOT_STICKY、API34+ 特殊用途前台类型、停止动作回写 resident=false 并移除前台通知、settings 关闭或非常驻自停、轮询长等待仅在设置变化或长空闲下屏幕亮/充电唤醒、可通知门控、绑定 null 与销毁注销广播）。
let MESSAGE_NOTIFICATION_SERVICE_NOTIFICATION_ID = 5100
let MESSAGE_NOTIFICATION_SERVICE_ACTION_STOP = "com.android.purebilibili.action.MESSAGE_NOTIFICATION_STOP"
let MESSAGE_NOTIFICATION_FOREGROUND_SPECIAL_USE_MIN_SDK = 34

func resolveMessageNotificationStartModeSpec(foregroundStarted: Bool, isStopAction: Bool) -> String {
    if !foregroundStarted { return "START_NOT_STICKY" }
    if isStopAction { return "START_NOT_STICKY_STOP" }
    return "START_STICKY"
}

func shouldStopMessageNotificationServiceForSettingsSpec(enabled: Bool, residentEnabled: Bool) -> Bool {
    !enabled || !residentEnabled
}

func shouldStopMessageNotificationPollingSpec(enabled: Bool, residentEnabled: Bool, canPostNotifications: Bool) -> Bool {
    !enabled || !residentEnabled || !canPostNotifications
}

func shouldWakeResidentPollEarlySpec(settingsChanged: Bool, idleMsIsLongResident: Bool, screenOn: Bool, charging: Bool) -> Bool {
    if settingsChanged { return true }
    return idleMsIsLongResident && (screenOn || charging)
}

func isMessageNotificationChargingBatteryStatusSpec(_ batteryStatus: Int, charging: Int, full: Int) -> Bool {
    batteryStatus == charging || batteryStatus == full
}

func shouldUnregisterMessageNotificationPowerReceiverSpec(wasRegistered: Bool) -> Bool {
    wasRegistered
}

func resolveMessageNotificationForegroundTypeSpec(sdkInt: Int) -> String {
    sdkInt >= MESSAGE_NOTIFICATION_FOREGROUND_SPECIAL_USE_MIN_SDK ? "SPECIAL_USE" : "0"
}