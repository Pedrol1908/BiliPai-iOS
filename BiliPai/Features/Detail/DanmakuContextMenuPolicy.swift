import Foundation

/// 上游 video/ui/components/DanmakuContextMenu.kt 的 Swift 对照：弹幕长按菜单（15 字撤回预览、屏蔽反馈文案、13 项举报原因码、mm:ss / h:mm:ss 时间戳跳转解析）。
enum DanmakuBlockActionTargetSpec: String, Equatable { case keyword = "KEYWORD", user = "USER" }

struct DanmakuReportReasonSpec: Equatable { var label: String; var code: Int }

let DANMAKU_REPORT_REASONS: [DanmakuReportReasonSpec] = [
    DanmakuReportReasonSpec(label: "违法违禁", code: 1),
    DanmakuReportReasonSpec(label: "色情低俗", code: 2),
    DanmakuReportReasonSpec(label: "赌博诈骗", code: 3),
    DanmakuReportReasonSpec(label: "人身攻击", code: 4),
    DanmakuReportReasonSpec(label: "侵犯隐私", code: 5),
    DanmakuReportReasonSpec(label: "垃圾广告", code: 6),
    DanmakuReportReasonSpec(label: "引战", code: 7),
    DanmakuReportReasonSpec(label: "剧透", code: 8),
    DanmakuReportReasonSpec(label: "恶意刷屏", code: 9),
    DanmakuReportReasonSpec(label: "视频无关", code: 10),
    DanmakuReportReasonSpec(label: "青少年不良信息", code: 12),
    DanmakuReportReasonSpec(label: "违法信息外链", code: 13),
    DanmakuReportReasonSpec(label: "其它", code: 11),
]

func resolveDanmakuRecallConfirmationPreview(text: String, maxLength: Int = 15) -> String {
    let normalized = text.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    if normalized.count <= maxLength { return normalized }
    return String(normalized.prefix(maxLength)) + "..."
}

func resolveDanmakuBlockActionFeedbackMessage(target: DanmakuBlockActionTargetSpec, changed: Bool) -> String {
    switch target {
    case .keyword: return changed ? "已加入屏蔽词，可在屏蔽管理里编辑" : "该屏蔽词已存在"
    case .user: return changed ? "已屏蔽该发送者，可在屏蔽管理里编辑" : "该发送者已在屏蔽列表中"
    }
}

func resolveDanmakuTimestampJumpMs(text: String) -> Int64? {
    let pattern = "(?<![\\d:])(\\d{1,2}):(\\d{2})(?::(\\d{2}))?(?![\\d:])"
    guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
    let ns = text as NSString
    guard let match = regex.firstMatch(in: text, options: [], range: NSRange(location: 0, length: ns.length)) else { return nil }
    let first = Int(ns.substring(with: match.range(at: 1))) ?? 0
    let second = Int(ns.substring(with: match.range(at: 2))) ?? 0
    let thirdRange = match.range(at: 3)
    if thirdRange.location == NSNotFound {
        return second < 60 ? (Int64(first) * 60 + Int64(second)) * 1000 : nil
    }
    let third = Int(ns.substring(with: thirdRange)) ?? 0
    return (second < 60 && third < 60) ? ((Int64(first) * 60 + Int64(second)) * 60 + Int64(third)) * 1000 : nil
}

func resolveValidDanmakuTimestampJumpMs(text: String, durationMs: Int64) -> Int64? {
    guard let target = resolveDanmakuTimestampJumpMs(text: text) else { return nil }
    return target > 0 && target < durationMs ? target : nil
}