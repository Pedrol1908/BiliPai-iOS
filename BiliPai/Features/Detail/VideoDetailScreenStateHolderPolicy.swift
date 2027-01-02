import Foundation

/// 上游 video/screen/VideoDetailScreenStateHolder.kt 的 Swift 对照：详情页状态宿主（连续播放器形变 240ms 时长常量与按剩余进度缩放；折叠态导航栏/相关卡片布局/自动竖屏入口/释放清理/字幕覆盖/初始页切换/内部 bvid 同步/评论初始化/附近接力/系统栏协调/全屏窗口与生命周期效果编排）。
let CONTINUOUS_PLAYER_MORPH_DURATION_MILLIS: Int64 = 240

func resolveContinuousPlayerMorphDurationMsSpec(remainingProgress: Float) -> Float {
    Float(CONTINUOUS_PLAYER_MORPH_DURATION_MILLIS) * remainingProgress
}

struct VideoDetailStateHolderEffectsSpec: Equatable {
    var hasRelatedCardLayoutProvider: Bool = true
    var runsAutoPortraitEntry: Bool = true
    var runsDisposeCleanup: Bool = true
    var keepsSubtitleOverrideState: Bool = true
    var runsInitialPageSwitch: Bool = true
    var syncsInternalBvid: Bool = true
    var initializesComments: Bool = true
    var runsNearbyControls: Bool = true
    var coordinatesSystemBars: Bool = true
    var hostsFullscreenWindowEffects: Bool = true
    var hostsFullscreenLifecycleEffects: Bool = true
}