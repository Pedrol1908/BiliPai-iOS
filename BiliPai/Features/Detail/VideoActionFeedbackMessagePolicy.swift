import Foundation

/// 上游 VideoActionFeedbackMessagePolicy.kt 的 Swift 对照：三连部分成功/失败提示。
enum VideoActionFeedbackMessagePolicy {
    static func resolveTripleActionFeedbackMessage(likeSuccess: Bool, coinSuccess: Bool, favoriteSuccess: Bool, coinFailureMessage: String?) -> String {
        if likeSuccess && coinSuccess && favoriteSuccess { return "三连完成" }
        var parts: [String] = []
        if likeSuccess { parts.append("已点赞") }
        if coinSuccess { parts.append("投币成功") }
        if favoriteSuccess { parts.append("已收藏") }
        if !parts.isEmpty { return parts.joined(separator: " ") }
        if let coinFailureMessage, !coinFailureMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return coinFailureMessage }
        return "三连失败"
    }
}