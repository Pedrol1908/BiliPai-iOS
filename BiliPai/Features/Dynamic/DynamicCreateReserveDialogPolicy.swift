import Foundation

/// 上游 dynamic/components/DynamicCreateReserveDialog.kt 的 Swift 对照：动态创建直播预约弹窗（日期/时间选择、标题、开始时间约束、提交中禁用与结果回调）。
struct DynamicCreateReserveDialogSpec: Equatable {
    var dateEpochDay: Int64
    var timeMinutes: Int
    var title: String
    var canSubmit: Bool
    var isSubmitting: Bool
    var validationMessage: String?
}

func resolveDynamicCreateReserveDialogSpec(dateEpochDay: Int64, timeMinutes: Int, title: String, nowEpochDay: Int64, nowMinutes: Int, isSubmitting: Bool) -> DynamicCreateReserveDialogSpec {
    let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
    let inPast = dateEpochDay < nowEpochDay || (dateEpochDay == nowEpochDay && timeMinutes <= nowMinutes)
    let message: String?
    if trimmed.isEmpty { message = "请输入预约标题" }
    else if inPast { message = "预约时间需晚于当前时间" }
    else { message = nil }
    return DynamicCreateReserveDialogSpec(dateEpochDay: dateEpochDay, timeMinutes: ((timeMinutes % 1440) + 1440) % 1440, title: trimmed, canSubmit: message == nil && !isSubmitting, isSubmitting: isSubmitting, validationMessage: message)
}

func resolveReserveStartAtMillis(epochDay: Int64, minutes: Int64) -> Int64 {
    epochDay * 86400 * 1000 + minutes * 60 * 1000
}