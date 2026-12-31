import Foundation

/// 上游 video/ui/components/DanmakuReportForm.kt 的 Swift 对照：弹幕举报原因合法性、原因 11 必填说明与提交内容裁剪。
func canSubmitDanmakuReport(reason: Int?, explanation: String, allowedReasons: Set<Int>) -> Bool {
    guard let reason, allowedReasons.contains(reason) else { return false }
    if reason == 11 { return !explanation.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    return true
}

func resolveDanmakuReportSubmission(reason: Int?, explanation: String, blockUser: Bool, allowedReasons: Set<Int>) -> (reason: Int, explanation: String, blockUser: Bool)? {
    guard let reason, canSubmitDanmakuReport(reason: reason, explanation: explanation, allowedReasons: allowedReasons) else { return nil }
    return (reason, explanation.trimmingCharacters(in: .whitespacesAndNewlines), blockUser)
}