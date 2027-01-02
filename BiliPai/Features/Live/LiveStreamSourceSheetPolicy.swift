import Foundation

/// 上游 live/components/LiveStreamSourceSheet.kt 的 Swift 对照：直播清晰度/线路源面板（源列表、当前选中、切换中禁用、清晰度标签与不可用提示）。
struct LiveStreamSourceSpec: Equatable {
    var id: String
    var label: String
    var qualityDesc: String?
    var isSelected: Bool
    var available: Bool
}

struct LiveStreamSourceSheetSpec: Equatable {
    var visible: Bool
    var sources: [LiveStreamSourceSpec]
    var isSwitching: Bool
    var errorMessage: String?
    var canRefresh: Bool
}

func resolveLiveStreamSourceSheetSpec(visible: Bool, sources: [(id: String, label: String, qualityDesc: String?, available: Bool)], currentId: String?, isSwitching: Bool, errorMessage: String?) -> LiveStreamSourceSheetSpec {
    let specs = sources.map { LiveStreamSourceSpec(id: $0.id, label: $0.label, qualityDesc: $0.qualityDesc, isSelected: $0.id == currentId, available: $0.available) }
    let trimmed = errorMessage?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return LiveStreamSourceSheetSpec(visible: visible, sources: specs, isSwitching: isSwitching, errorMessage: trimmed.isEmpty ? nil : trimmed, canRefresh: !isSwitching)
}

func shouldSwitchLiveStreamSource(isSwitching: Bool, available: Bool, isCurrent: Bool) -> Bool { !isSwitching && available && !isCurrent }