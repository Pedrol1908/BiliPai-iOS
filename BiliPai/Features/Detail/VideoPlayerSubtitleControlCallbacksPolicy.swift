import Foundation

/// 上游 video/ui/section/VideoPlayerSubtitleControlCallbacks.kt 的 Swift 对照：字幕总开关开启时按可用主/副轨选择默认显示模式，关闭回退 OFF。
func resolvePlayerSubtitleCallbacksDefaultDisplayMode(hasPrimaryTrack: Bool, hasSecondaryTrack: Bool) -> SubtitleDisplayMode {
    if hasPrimaryTrack && hasSecondaryTrack { return .both }
    if hasPrimaryTrack { return .primary }
    if hasSecondaryTrack { return .secondary }
    return .off
}

func resolveEnabledSubtitleDisplayMode(enabled: Bool, primarySelectable: Bool, secondarySelectable: Bool) -> SubtitleDisplayMode {
    if !enabled { return .off }
    return resolvePlayerSubtitleCallbacksDefaultDisplayMode(hasPrimaryTrack: primarySelectable, hasSecondaryTrack: secondarySelectable)
}