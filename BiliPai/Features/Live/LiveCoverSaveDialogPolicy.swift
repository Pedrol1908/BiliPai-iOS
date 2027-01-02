import Foundation

/// 上游 live/LiveCoverSaveDialog.kt 的 Swift 对照：直播封面保存确认弹窗（展示标题、保存中不可重复触发、结果提示后关闭）。
struct LiveCoverSaveDialogSpec: Equatable {
    var title: String = "保存封面"
    var message: String
    var confirmLabel: String = "保存"
    var dismissLabel: String = "取消"
    var coverUrl: String
    var triggersDismissAfterSave: Bool = true
}

func resolveLiveCoverSaveDialogSpec(roomTitle: String, coverUrl: String) -> LiveCoverSaveDialogSpec? {
    let url = coverUrl.trimmingCharacters(in: .whitespacesAndNewlines)
    if url.isEmpty { return nil }
    return LiveCoverSaveDialogSpec(message: roomTitle, coverUrl: url)
}

func shouldStartLiveCoverSave(isSaving: Bool, coverUrl: String) -> Bool {
    !isSaving && !coverUrl.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveLiveCoverSaveToast(saved: Bool) -> String { saved ? "封面已保存" : "封面保存失败" }