import Foundation

/// 上游 VideoPlayerDanmakuLoadPolicy.kt 的 Swift 对照：弹幕加载时长等待、引擎同步动作与宿主效果门控。
let DANMAKU_DURATION_READY_WAIT_MAX_MS: Int64 = 600
let DANMAKU_DURATION_READY_WAIT_INTERVAL_MS: Int64 = 100

struct VideoPlayerDanmakuLoadPolicy: Equatable {
    let shouldEnable: Bool
    let shouldLoadImmediately: Bool
    let durationHintMs: Int64
    var shouldLoad: Bool { shouldLoadImmediately }
}

enum VideoPlayerDanmakuEngineSyncAction: Equatable {
    case enable, keepCurrent, disableAndClear
}

enum VideoPlayerDanmakuPolicy {
    static func resolveVideoPlayerDanmakuLoadPolicy(cid: Int64, danmakuEnabled: Bool, durationHintMs: Int64 = 0) -> VideoPlayerDanmakuLoadPolicy {
        let canLoad = cid > 0 && danmakuEnabled
        return VideoPlayerDanmakuLoadPolicy(shouldEnable: canLoad, shouldLoadImmediately: canLoad, durationHintMs: max(0, durationHintMs))
    }

    static func resolveDanmakuDurationHintMs(playerDurationMs: Int64, metadataDurationMs: Int64) -> Int64 {
        playerDurationMs > 0 ? playerDurationMs : max(0, metadataDurationMs)
    }

    static func shouldWaitForDanmakuDuration(cid: Int64, danmakuEnabled: Bool, hasCachedData: Bool, durationHintMs: Int64) -> Bool {
        cid > 0 && danmakuEnabled && !hasCachedData && durationHintMs <= 0
    }

    static func resolveVideoPlayerDanmakuEngineSyncAction(danmakuEnabled: Bool, cid: Int64) -> VideoPlayerDanmakuEngineSyncAction {
        if !danmakuEnabled { return .disableAndClear }
        if cid > 0 { return .enable }
        return .keepCurrent
    }

    static func shouldKeepVideoPlayerDanmakuHost(danmakuHostActive: Bool, isPortraitFullscreen: Bool) -> Bool {
        danmakuHostActive && !isPortraitFullscreen
    }

    static func shouldRunVideoPlayerDanmakuHostEffects(danmakuHostActive: Bool, hostLifecycleStarted: Bool, isPortraitFullscreen: Bool = false) -> Bool {
        danmakuHostActive && hostLifecycleStarted && !isPortraitFullscreen
    }
}