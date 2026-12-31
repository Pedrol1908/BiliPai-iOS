import Foundation

/// 上游 video/ui/components/DanmakuSameSendConfirmation.kt 的 Swift 对照：重复弹幕确认弹窗的按钮可用性与文案。
struct DanmakuSameSendConfirmationState: Equatable {
    let text: String
    let isSending: Bool
    let errorMessage: String?

    var canDismiss: Bool { !isSending }

    var canConfirm: Bool {
        !isSending && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var confirmTitle: String { isSending ? "发送中..." : "发送" }
    var dismissTitle: String { "取消" }
}