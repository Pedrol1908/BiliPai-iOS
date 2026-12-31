import Foundation

/// 上游 video/ui/components/ReportReasonDialog.kt 的 Swift 对照：举报原因代码与文案列表。
struct ReportReason: Equatable {
    let code: Int
    let label: String
}

let VIDEO_REPORT_REASONS: [ReportReason] = [
    ReportReason(code: 1, label: "垃圾广告"),
    ReportReason(code: 2, label: "色情低俗"),
    ReportReason(code: 3, label: "刷屏"),
    ReportReason(code: 4, label: "标题党"),
    ReportReason(code: 5, label: "剧透"),
    ReportReason(code: 7, label: "人身攻击"),
    ReportReason(code: 8, label: "无关内容"),
    ReportReason(code: 0, label: "其他")
]

func reportReasonLabel(code: Int) -> String? {
    VIDEO_REPORT_REASONS.first { $0.code == code }?.label
}