import Foundation

/// 上游 video/ui/section/VideoPlayerSurfaceRecoveryEffects.kt 的 Swift 对照：播放器输出恢复（40 次×50ms 重绑、2×750ms 重试、450/180ms 全屏纹理宽限、冗余重绑跳过与暂停输出丢失恢复判定）。
let MEDIA_SWITCH_SURFACE_REBIND_ATTEMPTS = 40
let MEDIA_SWITCH_SURFACE_REBIND_INTERVAL_MS: Int64 = 50
let MEDIA_SWITCH_SURFACE_RETRY_ATTEMPTS = 2
let MEDIA_SWITCH_SURFACE_RETRY_INTERVAL_MS: Int64 = 750
let FULLSCREEN_TEXTURE_NATURAL_RENDER_GRACE_PLAYING_MS: Int64 = 450
let FULLSCREEN_TEXTURE_NATURAL_RENDER_GRACE_PAUSED_MS: Int64 = 180

func resolveFullscreenTextureNaturalRenderGraceMsSpec(playWhenReady: Bool) -> Int64 {
    playWhenReady ? FULLSCREEN_TEXTURE_NATURAL_RENDER_GRACE_PLAYING_MS : FULLSCREEN_TEXTURE_NATURAL_RENDER_GRACE_PAUSED_MS
}

func shouldSkipRedundantFullscreenTextureRebindSpec(isTextureSurface: Bool, isSurfaceAvailable: Bool, playerAlreadyBound: Bool, hasCurrentOutputFrame: Bool, isPlaybackBufferingOrIdle: Bool = false) -> Bool {
    if !isTextureSurface || !playerAlreadyBound { return false }
    return hasCurrentOutputFrame || !isSurfaceAvailable || isPlaybackBufferingOrIdle
}

func shouldRestorePausedVideoSpec(directVideo: Bool, playWhenReady: Bool, stopped: Bool, outputLost: Bool) -> Bool {
    directVideo && !playWhenReady && (stopped || outputLost)
}

func shouldRecoverMissingPausedOutputSpec(sameOutput: Bool, hasFrame: Bool, playing: Bool, advanced: Bool) -> Bool {
    sameOutput && !hasFrame && playing && advanced
}

func mediaSwitchRebindTotalWaitMs() -> Int64 { Int64(MEDIA_SWITCH_SURFACE_REBIND_ATTEMPTS) * MEDIA_SWITCH_SURFACE_REBIND_INTERVAL_MS }