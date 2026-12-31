import Foundation

/// 上游 ImagePreviewFeedbackPolicy.kt 的 Swift 对照：图片预览保存反馈触感等级。
enum ImagePreviewHapticFeedback: Equatable { case medium, light, heavy }

enum ImagePreviewFeedbackPolicy {
    static func resolveLongPressSaveStartFeedback() -> ImagePreviewHapticFeedback { .medium }
    static func resolveSaveFeedback(success: Bool) -> ImagePreviewHapticFeedback { success ? .light : .heavy }
}