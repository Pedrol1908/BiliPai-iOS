import Foundation

/// 上游 video/ui/pager/PortraitPageGestureModifier.kt 的 Swift 对照：竖屏单页点击结果（清屏优先退出、TOGGLE_PLAY_PAUSE 切播放并唤出控件、其余切控件）。
enum PortraitSingleTapOutcomeSpec: String, Equatable {
    case exitCleanScreen = "EXIT_CLEAN_SCREEN"
    case toggleControls = "TOGGLE_CONTROLS"
    case togglePlayPauseAndEnsureControlsVisible = "TOGGLE_PLAY_PAUSE_AND_ENSURE_CONTROLS_VISIBLE"
}

func resolvePortraitSingleTapOutcomeSpec(cleanScreen: Bool, singleTapAction: String) -> PortraitSingleTapOutcomeSpec {
    if cleanScreen { return .exitCleanScreen }
    if singleTapAction == "TOGGLE_PLAY_PAUSE" { return .togglePlayPauseAndEnsureControlsVisible }
    return .toggleControls
}

func portraitSingleTapTogglesPlayPause(_ outcome: PortraitSingleTapOutcomeSpec) -> Bool {
    outcome == .togglePlayPauseAndEnsureControlsVisible
}
func portraitSingleTapEnsuresControlsVisible(_ outcome: PortraitSingleTapOutcomeSpec) -> Bool {
    outcome != .exitCleanScreen
}