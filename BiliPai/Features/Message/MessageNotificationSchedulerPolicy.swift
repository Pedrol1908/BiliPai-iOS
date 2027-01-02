import Foundation

/// 上游 message/notification/MessageNotificationWorker.kt 的 Swift 对照：后台消息检查策略（成功/重试/异常吞掉、周期任务唯一名/网络约束/低电量约束）。
let MESSAGE_NOTIFICATION_UNIQUE_WORK_NAME = "message_notification_poll"

enum MessageNotificationWorkerOutcome: String, Equatable {
    case success = "SUCCESS", retry = "RETRY"
}

func resolveMessageNotificationWorkerOutcome(checkSucceeded: Bool, isIOException: Bool, isCancelled: Bool, isOtherException: Bool) -> MessageNotificationWorkerOutcome {
    if isCancelled { return .retry }
    if checkSucceeded { return .success }
    if isIOException { return .retry }
    if isOtherException { return .success }
    return .retry
}

struct MessageNotificationScheduleConfig: Equatable {
    var uniqueWorkName: String = MESSAGE_NOTIFICATION_UNIQUE_WORK_NAME
    var enabled: Bool
    var periodicMinutes: Int
    var requiresNetworkConnected: Bool = true
    var requiresBatteryNotLow: Bool
    var cancelsUniqueWorkWhenDisabled: Bool = true
}

func resolveMessageNotificationScheduleConfig(enabled: Bool, mode: String) -> MessageNotificationScheduleConfig? {
    if !enabled { return nil }
    let periodicMinutes = mode.uppercased().contains("FAST") ? 15 : 30
    return MessageNotificationScheduleConfig(enabled: true, periodicMinutes: periodicMinutes, requiresBatteryNotLow: !mode.uppercased().contains("FAST"))
}

func shouldMessageNotificationWorkerRetryOnIOException() -> Bool { true }