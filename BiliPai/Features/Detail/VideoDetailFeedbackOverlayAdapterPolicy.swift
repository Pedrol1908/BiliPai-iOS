import Foundation

/// 上游 video/screen/VideoDetailFeedbackOverlayAdapter.kt 的 Swift 对照：详情反馈浮层适配（可见性、IME 与安全区内边距、赞踩选择、提交禁用与错误提示）。
struct VideoDetailFeedbackOverlayAdapterSpec: Equatable {
    var visible: Bool
    var appliesImeAndSafeInsets: Bool = true
    var maxWidthDp: Float = 360
    var selectedFeedback: String?
    var canSubmit: Bool
    var isSubmitting: Bool
    var errorMessage: String?
}

func resolveVideoDetailFeedbackOverlayAdapterSpec(visible: Bool, selectedFeedback: String?, feedbackText: String, isSubmitting: Bool, errorMessage: String?) -> VideoDetailFeedbackOverlayAdapterSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return VideoDetailFeedbackOverlayAdapterSpec(visible: visible, selectedFeedback: selectedFeedback, canSubmit: visible && !isSubmitting && (selectedFeedback != nil || !feedbackText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty), isSubmitting: isSubmitting, errorMessage: trimmed.isEmpty ? nil : trimmed)
}

func shouldDismissVideoDetailFeedbackOverlayOnSubmitSuccess(succeeded: Bool) -> Bool { succeeded }