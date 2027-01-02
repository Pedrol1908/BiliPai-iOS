import Foundation

/// 上游 video/screen/VideoDetailRenderContracts.kt 的 Swift 对照：详情渲染动作契约（清晰度切换、重载、CDN 切换/探测、音频模式、睡眠定时、切集与意图、续播提示关闭等可用性校验）。
struct VideoDetailPlaybackActionsSpec: Equatable {
    var canResolveNextWatch: Bool
    var canPlayNextWatch: Bool
    var canChangeQuality: Bool
    var canReloadVideo: Bool
    var canSwitchCdn: Bool
    var canProbeCdnCandidates: Bool
    var canSetAudioMode: Bool
    var canSetSleepTimer: Bool
    var canSwitchPage: Bool
    var canJumpToLastPlayedPart: Bool
}

func resolveVideoDetailPlaybackActionsSpec(pageCount: Int, cdnCount: Int, hasPlayback: Bool, hasNextWatchSuggestion: Bool) -> VideoDetailPlaybackActionsSpec {
    VideoDetailPlaybackActionsSpec(canResolveNextWatch: hasPlayback, canPlayNextWatch: hasPlayback && hasNextWatchSuggestion, canChangeQuality: hasPlayback, canReloadVideo: hasPlayback, canSwitchCdn: hasPlayback && cdnCount > 1, canProbeCdnCandidates: cdnCount > 0, canSetAudioMode: hasPlayback, canSetSleepTimer: true, canSwitchPage: pageCount > 1, canJumpToLastPlayedPart: pageCount > 0)
}

func resolveVideoDetailSwitchPageIntentIntentionalKinds() -> [String] { ["AUTO_NEXT", "MANUAL", "LAST_PLAYED"] }
func shouldDismissPartResumeNoticeAfterJump() -> Bool { true }