import Foundation

/// 上游 video/ui/overlay/PlayerSponsorSegmentsPanel.kt 的 Swift 对照：播放器 SponsorBlock 片段面板（片段列表、当前段高亮、分类开关、提交进度与操作）。
struct PlayerSponsorSegmentItemSpec: Equatable {
    var uuid: String
    var label: String
    var timeRangeLabel: String
    var isCurrent: Bool
    var isUnlocked: Bool
}

struct PlayerSponsorSegmentsPanelSpec: Equatable {
    var visible: Bool
    var segments: [PlayerSponsorSegmentItemSpec]
    var enabledCategories: [String]
    var autoSkipEnabled: Bool
    var canSubmitProgress: Bool
    var errorMessage: String?
}

func resolvePlayerSponsorSegmentsPanelSpec(visible: Bool, segments: [(uuid: String, label: String, startMs: Int64, endMs: Int64, category: String)], currentUuid: String?, enabledCategories: Set<String>, autoSkip: Bool, categoryUnlocked: (String) -> Bool, errorMessage: String?) -> PlayerSponsorSegmentsPanelSpec {
    let items = segments.map { segment in
        let s = max(segment.startMs, 0) / 1000
        let e = max(segment.endMs, 0) / 1000
        return PlayerSponsorSegmentItemSpec(uuid: segment.uuid, label: segment.label, timeRangeLabel: String(format: "%d:%02d-%d:%02d", s / 60, s % 60, e / 60, e % 60), isCurrent: segment.uuid == currentUuid, isUnlocked: categoryUnlocked(segment.category))
    }
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return PlayerSponsorSegmentsPanelSpec(visible: visible, segments: items, enabledCategories: enabledCategories.sorted(), autoSkipEnabled: autoSkip, canSubmitProgress: visible && trimmed.isEmpty && !segments.isEmpty, errorMessage: trimmed.isEmpty ? nil : trimmed)
}