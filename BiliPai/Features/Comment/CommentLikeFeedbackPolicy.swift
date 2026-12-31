import Foundation

/// 上游 CommentLikeFeedback.kt 的 Swift 对照：
/// 失败始终提示；点赞/取消点赞成功默认静默，仅开启提示条开关时显示。
enum CommentLikeFeedbackPolicy {
    static func shouldShowLikeFeedbackMessage(success: Bool, bannerEnabled: Bool) -> Bool {
        !success || bannerEnabled
    }

    static func feedbackMessage(liked: Bool) -> String {
        liked ? "已点赞" : "已取消点赞"
    }
}
