import Foundation

/// 上游 video/ui/overlay/PiliSponsorMenuSession.kt 的 Swift 对照：Pili SponsorBlock 菜单会话（片段行为、数据源模式、跳过按钮显隐、进度标记提交与错误提示）。
struct PiliSponsorMenuSessionSpec: Equatable {
    var pluginEnabled: Bool
    var dataSourceMode: String
    var segmentBehavior: String
    var hasActiveSegment: Bool
    var showsSkipButton: Bool
    var canSubmitProgressMarker: Bool
    var errorMessage: String?
}

func resolvePiliSponsorMenuSessionSpec(pluginEnabled: Bool, dataSourceMode: String, segmentBehavior: String, activeSegmentUuid: String?, errorMessage: String?) -> PiliSponsorMenuSessionSpec {
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let hasSegment = !(activeSegmentUuid?.isEmpty ?? true)
    let showsSkip = pluginEnabled && hasSegment && segmentBehavior != "IGNORE"
    return PiliSponsorMenuSessionSpec(pluginEnabled: pluginEnabled, dataSourceMode: dataSourceMode, segmentBehavior: segmentBehavior, hasActiveSegment: hasSegment, showsSkipButton: showsSkip, canSubmitProgressMarker: pluginEnabled && dataSourceMode != "LOCAL_ONLY", errorMessage: trimmed.isEmpty ? nil : trimmed)
}

func shouldAutoSkipPiliSponsorSegment(segmentBehavior: String) -> Bool { segmentBehavior == "AUTO_SKIP" }
func shouldPropagateSponsorMenuCancellation() -> Bool { true }