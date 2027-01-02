import Foundation

/// 上游 settings/PlaybackSpeedOptionsMenuPreference.kt 的 Swift 对照：倍速选项菜单紧凑入口、编辑器最大高度 75% 与选项摘要。
let PLAYBACK_SPEED_EDITOR_MAX_HEIGHT_FRACTION: Float = 0.75
let PLAYBACK_SPEED_EDITOR_VERTICAL_PADDING_DP = 16

struct PlaybackSpeedMenuState: Equatable {
    var options: [Float]
    var defaultSpeed: Float
    var editorVisible: Bool = false

    var summaryTitle: String { "播放速度选项" }
    var summarySubtitle: String { "自定义长按倍速与菜单中可选的倍速档位" }
    var summaryValue: String { "\(options.count) 个选项" }
}

func resolvePlaybackSpeedEditorMaxHeightDp(screenHeightDp: Float) -> Float {
    max(screenHeightDp, 0) * PLAYBACK_SPEED_EDITOR_MAX_HEIGHT_FRACTION
}

func openPlaybackSpeedEditor(_ state: inout PlaybackSpeedMenuState) { state.editorVisible = true }
func dismissPlaybackSpeedEditor(_ state: inout PlaybackSpeedMenuState) { state.editorVisible = false }

/// 保留有效倍速（0.25...4.0）并去重排序，默认倍速必须存在于选项中。
func normalizePlaybackSpeedOptions(_ options: [Float], defaultSpeed: Float) -> (options: [Float], defaultSpeed: Float) {
    var unique = Set<Float>()
    var normalized: [Float] = []
    for speed in options {
        let clamped = min(max(speed, 0.25), 4.0)
        let rounded = (clamped * 100).rounded() / 100
        if unique.insert(rounded).inserted { normalized.append(rounded) }
    }
    normalized.sort()
    if normalized.isEmpty { normalized = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0] }
    let resolvedDefault = normalized.contains(defaultSpeed) ? defaultSpeed : 1.0
    return (normalized, normalized.contains(resolvedDefault) ? resolvedDefault : normalized[0])
}