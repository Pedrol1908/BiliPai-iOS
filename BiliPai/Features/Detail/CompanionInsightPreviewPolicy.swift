import Foundation

/// 上游 video/companion/CompanionInsightPreview.kt 的 Swift 对照：伴侣洞察预览（端点提示、时间戳跳转、选择洞察、无障碍实时区域播报）。
struct CompanionInsightPreviewSpec: Equatable {
    var title: String
    var timestampLabel: String
    var timestampSeconds: Int
    var endpointNotice: String?
    var liveRegionEnabled: Bool = true
    var canSelect: Bool = true
}

func formatCompanionInsightTimestamp(_ seconds: Int) -> String {
    let clamped = max(seconds, 0)
    let m = clamped / 60
    let s = clamped % 60
    return String(format: "%02d:%02d", m, s)
}

func resolveCompanionInsightPreviewSpec(title: String, timestampSeconds: Int, endpoint: String?, endpointNoticeEnabled: Bool) -> CompanionInsightPreviewSpec {
    let trimmedEndpoint = endpoint?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let notice: String? = (endpointNoticeEnabled && trimmedEndpoint.isEmpty) ? "未配置个人端点，洞察仅在本机生成" : nil
    return CompanionInsightPreviewSpec(title: title, timestampLabel: formatCompanionInsightTimestamp(timestampSeconds), timestampSeconds: max(timestampSeconds, 0), endpointNotice: notice, canSelect: !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
}