import Foundation

/// 上游 bangumi/ui/player/BangumiPlayerComponents.kt 的 Swift 对照：番剧播放器组件策略（手势模式 BangumiGestureMode 五态 None/Brightness/Volume/Seek/SwipeToFullscreen；播放器视图 BangumiPlayerView 承载视频输出绑定 BindBangumiVideoOutput 与弹幕层 BangumiDanmakuLayer 及封面占位 BangumiPlaybackCover；进度条有迷你进度条 BangumiMiniProgressBar 与细进度条 BangumiSlimProgressBar；画质菜单 BangumiQualityMenu 由可接受画质与描述列表驱动；长按倍速状态 BangumiLongPressSpeedState 由 rememberBangumiLongPressSpeedState 管理，持有按住状态与倍速）。
enum BangumiPlayerComponentsSpecGestureMode: String, CaseIterable {
    case none = "None"
    case brightness = "Brightness"
    case volume = "Volume"
    case seek = "Seek"
    case swipeToFullscreen = "SwipeToFullscreen"
}

struct BangumiPlayerComponentsSpecQualityOption: Equatable {
    let quality: Int
    let description: String
}

struct BangumiPlayerComponentsSpecLongPressSpeedState: Equatable {
    var isHolding: Bool = false
    var speed: Float = 1.0
    let speedWhenHolding: Float = 2.0
}

func resolveBangumiPlayerComponentsSpecGestureMode(axis: String, isLocked: Bool, isLive: Bool) -> BangumiPlayerComponentsSpecGestureMode {
    if isLocked { return .none }
    if axis == "horizontal" { return .seek }
    if isLive { return .none }
    return .brightness
}

func buildBangumiPlayerComponentsSpecQualityOptions(acceptQuality: [Int], acceptDescription: [String]) -> [BangumiPlayerComponentsSpecQualityOption] {
    acceptQuality.enumerated().map { index, quality in
        BangumiPlayerComponentsSpecQualityOption(quality: quality, description: index < acceptDescription.count ? acceptDescription[index] : String(quality))
    }
}

func resolveBangumiPlayerComponentsSpecCurrentQualityLabel(options: [BangumiPlayerComponentsSpecQualityOption], quality: Int) -> String {
    options.first { $0.quality == quality }?.description ?? ""
}

func resolveBangumiPlayerComponentsSpecProgressFraction(positionMs: Int64, durationMs: Int64) -> Double {
    guard durationMs > 0 else { return 0 }
    let raw = Double(positionMs) / Double(durationMs)
    return min(max(raw, 0), 1)
}

func resolveBangumiPlayerComponentsSpecSlimProgressFraction(bufferedMs: Int64, positionMs: Int64, durationMs: Int64) -> (played: Double, buffered: Double) {
    guard durationMs > 0 else { return (0, 0) }
    let played = min(max(Double(positionMs) / Double(durationMs), 0), 1)
    let buffered = min(max(Double(bufferedMs) / Double(durationMs), 0), 1)
    return (played, max(played, buffered))
}

func resolveBangumiPlayerComponentsSpecLongPressSpeed(state: BangumiPlayerComponentsSpecLongPressSpeedState, holding: Bool) -> BangumiPlayerComponentsSpecLongPressSpeedState {
    var next = state
    next.isHolding = holding
    next.speed = holding ? state.speedWhenHolding : 1.0
    return next
}

func shouldShowBangumiPlayerComponentsSpecPlaybackCover(hasRenderedFirstFrame: Bool, hasPlaybackError: Bool) -> Bool {
    !hasRenderedFirstFrame || hasPlaybackError
}

func shouldShowBangumiPlayerComponentsSpecMiniProgressBar(controlsVisible: Bool, isFullscreen: Bool) -> Bool {
    !controlsVisible && !isFullscreen
}