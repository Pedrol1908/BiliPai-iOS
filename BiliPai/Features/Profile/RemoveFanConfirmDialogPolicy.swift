import Foundation

/// 上游 following/RemoveFanConfirmDialog.kt 的 Swift 对照：移除粉丝确认弹窗标题/正文（空名回退“该用户”）与确认/取消按钮文案。
struct RemoveFanConfirmDialogSpec: Equatable {
    var title: String = "移除粉丝"
    var message: String
    var confirmLabel: String = "移除"
    var dismissLabel: String = "取消"
}

func resolveRemoveFanConfirmDialogSpec(name: String) -> RemoveFanConfirmDialogSpec {
    let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
    let displayName = trimmed.isEmpty ? "该用户" : trimmed
    return RemoveFanConfirmDialogSpec(message: "确定要将 \(displayName) 从粉丝列表中移除吗？")
}

func shouldConfirmRemoveFan(confirmed: Bool, busy: Bool) -> Bool { confirmed && !busy }