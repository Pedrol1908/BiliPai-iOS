import Foundation

/// 上游 bangumi/ui/player/BangumiPlayerFeatures.kt 的 Swift 对照：番剧播放页特性（字幕轨加载与自动偏好、前台恢复刷新、亮度/音量拖动与延迟隐藏）。
struct BangumiPlayerFeaturesSpec: Equatable, Hashable {
    var hasSubtitleTracks: Bool
    var subtitlePreference: String
    var subtitleFeatureEnabled: Bool
    var reloadsOnForegroundResume: Bool = true
    var supportsBrightnessDrag: Bool = true
    var supportsVolumeDrag: Bool = true
    var controlsHideDelayMs: Int64 = 4000
}

func resolveBangumiPlayerFeaturesSpec(subtitleTrackCount: Int, subtitleFeatureEnabled: Bool, preference: String) -> BangumiPlayerFeaturesSpec {
    BangumiPlayerFeaturesSpec(hasSubtitleTracks: subtitleTrackCount > 0, subtitlePreference: preference, subtitleFeatureEnabled: subtitleFeatureEnabled)
}

func shouldReloadBangumiSubtitleTracksOnResume(lifecycleResumed: Bool, previousResumed: Bool) -> Bool { lifecycleResumed && !previousResumed }
func shouldHideBangumiPlayerControls(idleMs: Int64, delayMs: Int64 = 4000) -> Bool { idleMs >= delayMs }