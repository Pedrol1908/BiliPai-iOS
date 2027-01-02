import Foundation

/// 上游 dynamic/notification/LiveReserveReminderScheduler.kt 的 Swift 对照：预约开播提醒（提前 10 分钟调度、无效/过期取消、唯一任务覆盖）。
let LIVE_RESERVE_REMINDER_LEAD_MILLIS: Int64 = 10 * 60 * 1000

enum LiveReserveReminderDecision: Equatable {
    case ignore
    case cancel(reserveId: Int64)
    case schedule(reserveId: Int64, dynamicId: String, title: String, startAtMillis: Int64, initialDelayMs: Int64, workName: String)
}

func resolveLiveReserveReminderWorkName(_ reserveId: Int64) -> String { "live_reserve_reminder_\(reserveId)" }

/// reserveId<=0 忽略；dynamicId 空白/开播时间缺失/已开播则取消；否则安排在开播前 10 分钟（不早于当前）。
func resolveLiveReserveReminderDecision(reserveId: Int64, dynamicId: String, title: String, startAtMillis: Int64?, nowMillis: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> LiveReserveReminderDecision {
    if reserveId <= 0 { return .ignore }
    guard let start = startAtMillis, !dynamicId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return .cancel(reserveId: reserveId) }
    if start <= nowMillis { return .cancel(reserveId: reserveId) }
    let reminderAt = start - LIVE_RESERVE_REMINDER_LEAD_MILLIS
    return .schedule(reserveId: reserveId, dynamicId: dynamicId, title: title, startAtMillis: start, initialDelayMs: max(reminderAt - nowMillis, 0), workName: resolveLiveReserveReminderWorkName(reserveId))
}

func shouldReplaceExistingLiveReserveReminder() -> Bool { true }

func shouldCancelLiveReserveNotificationOnSchedule(reserveId: Int64) -> Bool { reserveId > 0 }