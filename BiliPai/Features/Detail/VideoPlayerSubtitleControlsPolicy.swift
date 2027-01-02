import Foundation

/// 上游 video/ui/section/VideoPlayerSubtitleControls.kt 的 Swift 对照：播放器字幕控制（按自动偏好解析显示模式、可用性、字号档位、轨道标签与音量抑制）。
struct VideoPlayerSubtitleControlsSpec: Equatable {
    var available: Bool
    var displayMode: String
    var autoPreference: String
    var fontSizeScale: Float
    var trackLabel: String?
    var canOpenMenu: Bool
}

func normalizePlayerSubtitleControlsDisplayMode(_ raw: String) -> String {
    switch raw {
    case "OFF", "PRIMARY_ONLY", "SECONDARY_ONLY", "BILINGUAL": return raw
    default: return "OFF"
    }
}

func resolveSubtitleDisplayModeByAutoPreference(currentMode: String, autoPreference: String, hasBilingual: Bool, hasAnyTrack: Bool) -> String {
    if !hasAnyTrack { return "OFF" }
    switch autoPreference {
    case "AUTO_BILINGUAL": return hasBilingual ? "BILINGUAL" : "PRIMARY_ONLY"
    case "AUTO_PRIMARY": return "PRIMARY_ONLY"
    default: return normalizePlayerSubtitleControlsDisplayMode(currentMode)
    }
}

func resolveVideoPlayerSubtitleControlsSpec(hasTracks: Bool, currentMode: String, autoPreference: String, hasBilingual: Bool, fontSizeScale: Float, trackLabel: String?) -> VideoPlayerSubtitleControlsSpec {
    let mode = resolveSubtitleDisplayModeByAutoPreference(currentMode: currentMode, autoPreference: autoPreference, hasBilingual: hasBilingual, hasAnyTrack: hasTracks)
    return VideoPlayerSubtitleControlsSpec(available: hasTracks, displayMode: mode, autoPreference: autoPreference, fontSizeScale: min(max(fontSizeScale, 0.6), 2), trackLabel: trackLabel, canOpenMenu: hasTracks)
}