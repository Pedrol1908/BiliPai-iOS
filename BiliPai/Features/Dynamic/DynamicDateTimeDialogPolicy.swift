import Foundation

/// 上游 dynamic/components/DynamicDateTimeDialog.kt 的 Swift 对照：动态发布时间选择弹窗（日期+时间输入校验、IME 适配、确认/取消、时间格式化）。
struct DynamicDateTimeDialogSpec: Equatable {
    var dateText: String
    var timeText: String
    var canConfirm: Bool
    var validationMessage: String?
    var appliesImePadding: Bool = true
    var usesKeyboardInput: Bool = true
}

func parseDynamicDateTime(dateText: String, timeText: String) -> (year: Int, month: Int, day: Int, hour: Int, minute: Int)? {
    let dateParts = dateText.split(separator: "-").compactMap { Int($0) }
    let timeParts = timeText.split(separator: ":").compactMap { Int($0) }
    guard dateParts.count == 3, timeParts.count == 2 else { return nil }
    let (y, m, d) = (dateParts[0], dateParts[1], dateParts[2])
    let (h, min) = (timeParts[0], timeParts[1])
    guard (1...12).contains(m), (1...31).contains(d), (0...23).contains(h), (0...59).contains(min) else { return nil }
    return (y, m, d, h, min)
}

func resolveDynamicDateTimeDialogSpec(initialDate: String, initialTime: String, dateText: String, timeText: String) -> DynamicDateTimeDialogSpec {
    let parsed = parseDynamicDateTime(dateText: dateText, timeText: timeText)
    return DynamicDateTimeDialogSpec(dateText: dateText.isEmpty ? initialDate : dateText, timeText: timeText.isEmpty ? initialTime : timeText, canConfirm: parsed != nil, validationMessage: parsed == nil ? "日期或时间格式无效" : nil)
}

func formatDynamicDateTime(year: Int, month: Int, day: Int, hour: Int, minute: Int) -> String {
    String(format: "%04d-%02d-%02d %02d:%02d", year, month, day, hour, minute)
}