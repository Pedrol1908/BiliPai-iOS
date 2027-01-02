import Foundation

/// 上游 home/components/HomeNotInterestedReasonSheet.kt 的 Swift 对照：首页不感兴趣原因面板（原因列表、选择后提交反馈并关闭、空白类型、导航栏内边距）。
struct HomeNotInterestedReasonSpec: Equatable {
    var videoId: String
    var reasons: [String]
    var selectedReason: String?
    var canSubmit: Bool
    var appliesNavigationBarPadding: Bool = true
    var dismissesAfterSubmit: Bool = true
}

func resolveHomeNotInterestedReasonSpec(videoId: String, reasons: [String], selectedReason: String?) -> HomeNotInterestedReasonSpec {
    let validSelection = selectedReason.flatMap { reasons.contains($0) ? $0 : nil }
    return HomeNotInterestedReasonSpec(videoId: videoId, reasons: reasons, selectedReason: validSelection, canSubmit: validSelection != nil && !videoId.isEmpty)
}

func resolveHomeNotInterestedFeedbackType(reason: String) -> String {
    reason.contains("UP") || reason.contains("作者") ? "NOT_INTERESTED_UP" : "NOT_INTERESTED_VIDEO"
}