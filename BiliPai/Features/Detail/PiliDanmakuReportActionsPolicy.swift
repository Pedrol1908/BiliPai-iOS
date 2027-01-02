import Foundation

/// 上游 video/ui/components/PiliDanmakuReportActions.kt 的 Swift 对照：弹幕举报提交（ID 非法直接提示；说明文本去空白；成功后按需屏蔽用户；取消透传）。
struct PiliDanmakuReportRequest: Equatable {
    var cid: Int64
    var dmid: Int64
    var reason: Int
    var explanation: String
    var userHash: String
    var blockUser: Bool
}

func isValidPiliDanmakuReportIds(cid: Int64, dmid: Int64) -> Bool { cid > 0 && dmid > 0 }

func resolvePiliDanmakuReportContent(_ explanation: String) -> String {
    explanation.trimmingCharacters(in: .whitespacesAndNewlines)
}

func resolvePiliDanmakuReportMessage(succeeded: Bool, errorMessage: String?, invalidIds: Bool) -> String {
    if invalidIds { return "举报参数无效" }
    if succeeded { return "举报成功" }
    let message = (errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "")
    return "举报失败：\(message.isEmpty ? "未知错误" : message)"
}

func shouldBlockDanmakuUserAfterReport(succeeded: Bool, blockUser: Bool, userHash: String) -> Bool {
    succeeded && blockUser && !userHash.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func shouldPropagateDanmakuReportCancellation() -> Bool { true }