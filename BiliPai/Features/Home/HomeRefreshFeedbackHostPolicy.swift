import Foundation

/// 上游 home/HomeRefreshFeedbackHost.kt 的 Swift 对照：首页刷新反馈宿主（进度/失败/可撤销提示的时长策略、撤销动作与确认弹窗；隔离在独立作用域避免重组分页）。
struct HomeRefreshFeedbackSpec: Equatable {
    var message: String
    var actionLabel: String?
    var durationMillis: Int64
    var isIndefinite: Bool
    var showsUndo: Bool
    var isolatedFromPagerComposition: Bool = true
}

func resolveHomeRefreshFeedbackSpec(kind: String, message: String?) -> HomeRefreshFeedbackSpec {
    let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let text = trimmed.isEmpty ? (kind == "ERROR" ? "刷新失败" : "已刷新") : trimmed
    switch kind {
    case "ERROR": return HomeRefreshFeedbackSpec(message: text, actionLabel: "重试", durationMillis: 6000, isIndefinite: false, showsUndo: false)
    case "UNDO": return HomeRefreshFeedbackSpec(message: text, actionLabel: "撤销", durationMillis: 5000, isIndefinite: false, showsUndo: true)
    case "BLOCKED": return HomeRefreshFeedbackSpec(message: text, actionLabel: nil, durationMillis: 0, isIndefinite: true, showsUndo: false)
    default: return HomeRefreshFeedbackSpec(message: text, actionLabel: nil, durationMillis: 2500, isIndefinite: false, showsUndo: false)
    }
}

func shouldDismissHomeRefreshFeedback(durationMillis: Int64, elapsedMillis: Int64, isIndefinite: Bool) -> Bool {
    !isIndefinite && durationMillis > 0 && elapsedMillis >= durationMillis
}