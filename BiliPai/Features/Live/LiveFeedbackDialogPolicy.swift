import Foundation

/// 上游 live/LiveFeedbackDialog.kt 的 Swift 对照：直播间反馈弹窗（提交中防重复；成功后关闭并提示；失败转用户可读文案；按房间隔离状态）。
struct LiveFeedbackDialogState: Equatable {
    var roomId: Int64
    var submitting: Bool = false
    var selectedReason: String? = nil
    var errorMessage: String? = nil
}

func shouldSubmitLiveFeedback(_ state: LiveFeedbackDialogState) -> Bool { !state.submitting }

func resolveLiveFeedbackSubmitOutcome(state: inout LiveFeedbackDialogState, succeeded: Bool, errorMessage: String?) -> String {
    state.submitting = false
    if succeeded {
        state.errorMessage = nil
        return "DISMISS"
    }
    let message = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    state.errorMessage = message.isEmpty ? "反馈提交失败" : message
    return "SHOW_ERROR"
}

func shouldResetLiveFeedbackStateOnRoomChange(oldRoomId: Int64, newRoomId: Int64) -> Bool { oldRoomId != newRoomId }