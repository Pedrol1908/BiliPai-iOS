import Foundation

/// 上游 SubtitleControlModel.kt 的 Swift 对照：字幕控制 UI 状态与回调。
enum SubtitleDisplayMode: String, CaseIterable, Equatable {
    case off, primary, secondary, both
}

struct SubtitleTrackOption: Equatable {
    let id: String
    let label: String
}

struct SubtitleControlUiState: Equatable {
    var trackAvailable: Bool = false
    var primaryAvailable: Bool = false
    var secondaryAvailable: Bool = false
    var enabled: Bool = true
    var displayMode: SubtitleDisplayMode = .off
    var primaryLabel: String = "中文"
    var secondaryLabel: String = "英文"
    var trackOptions: [SubtitleTrackOption] = []
    var largeTextEnabled: Bool = false
    var positionLocked: Bool = true
}

struct SubtitleControlCallbacks {
    var onDisplayModeChange: (SubtitleDisplayMode) -> Void = { _ in }
    var onEnabledChange: (Bool) -> Void = { _ in }
    var onTrackSelected: (String) -> Void = { _ in }
    var onLargeTextChange: (Bool) -> Void = { _ in }
    var onPositionLockedChange: (Bool) -> Void = { _ in }
}