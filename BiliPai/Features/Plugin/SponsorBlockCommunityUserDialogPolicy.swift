import Foundation

/// 上游 plugin/SponsorBlockCommunityUserDialog.kt 的 Swift 对照：SponsorBlock 社区用户弹窗（用户名与章节分段、复制用户名、投票数加载/提交与错误态）。
struct SponsorBlockCommunityUserDialogSpec: Equatable {
    var visible: Bool
    var userName: String
    var segments: [String]
    var isLoading: Bool
    var isSubmitting: Bool
    var errorMessage: String?
    var canCopyUserName: Bool
    var canSubmit: Bool
}

func resolveSponsorBlockCommunityUserDialogSpec(visible: Bool, userName: String, segments: [String], isLoading: Bool, isSubmitting: Bool, errorMessage: String?) -> SponsorBlockCommunityUserDialogSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return SponsorBlockCommunityUserDialogSpec(visible: visible, userName: userName, segments: segments, isLoading: isLoading, isSubmitting: isSubmitting, errorMessage: trimmed.isEmpty ? nil : trimmed, canCopyUserName: !userName.isEmpty, canSubmit: visible && !isLoading && !isSubmitting && trimmed.isEmpty)
}

func formatSponsorBlockSegmentRange(startMs: Int64, endMs: Int64) -> String {
    let s = max(startMs, 0) / 1000
    let e = max(endMs, 0) / 1000
    return String(format: "%d:%02d - %d:%02d", s / 60, s % 60, e / 60, e % 60)
}