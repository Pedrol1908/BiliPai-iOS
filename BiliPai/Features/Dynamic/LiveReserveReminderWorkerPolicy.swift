import Foundation

/// 上游 dynamic/notification/LiveReserveReminderWorker.kt 的 Swift 对照：直播预约提醒后台任务（输入校验不过直接失败；到时发提醒通知并带预约路由；已开播/过期不发）。
let LIVE_RESERVE_REMINDER_KEY_RESERVE_ID = "reserve_id"
let LIVE_RESERVE_REMINDER_KEY_DYNAMIC_ID = "dynamic_id"
let LIVE_RESERVE_REMINDER_KEY_TITLE = "title"
let LIVE_RESERVE_REMINDER_KEY_START_AT = "start_at"

struct LiveReserveReminderInput: Equatable {
    var reserveId: Int64
    var dynamicId: String
    var title: String
    var startAtMillis: Int64
}

struct LiveReserveReminderResult: Equatable {
    var outcome: String
    var shouldNotify: Bool
    var navigationRoute: String?
}

func resolveLiveReserveReminderResult(input: LiveReserveReminderInput, nowMillis: Int64) -> LiveReserveReminderResult {
    if input.reserveId <= 0 || input.dynamicId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || input.startAtMillis <= 0 {
        return LiveReserveReminderResult(outcome: "FAILURE", shouldNotify: false, navigationRoute: nil)
    }
    if nowMillis >= input.startAtMillis {
        return LiveReserveReminderResult(outcome: "SUCCESS", shouldNotify: false, navigationRoute: nil)
    }
    return LiveReserveReminderResult(outcome: "SUCCESS", shouldNotify: true, navigationRoute: "bilibili://live/reserve/\(input.reserveId)")
}

func resolveLiveReserveReminderTime(startAtMillis: Int64, nowMillis: Int64) -> Int64 { max(startAtMillis - nowMillis, 0) }