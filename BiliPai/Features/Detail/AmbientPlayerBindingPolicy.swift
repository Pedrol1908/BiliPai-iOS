import Foundation

/// 上游 video/ambient/AmbientPlayerBinding.kt 的 Swift 对照：环境光播放器绑定（前台、非排除、非 HDR/Anime4K/转场、首帧就绪才抓帧；状态栏环境帧与捕获节流）。
struct AmbientPlayerBindingSpec: Equatable {
    var eligible: Bool
    var foreground: Bool
    var quality: Int
    var width: Int
    var height: Int
    var capturesStatusBarFrame: Bool
    var captureIntervalMs: Int64 = 400
}

func resolveAmbientPlayerBindingSpec(foreground: Bool, excluded: Bool, hdr: Bool, anime4k: Bool, transitioning: Bool, firstFrameReady: Bool, statusBar: Bool, width: Int, height: Int, quality: Int) -> AmbientPlayerBindingSpec {
    let eligible = foreground && !excluded && !hdr && !anime4k && !transitioning && firstFrameReady && width > 0 && height > 0
    return AmbientPlayerBindingSpec(eligible: eligible, foreground: foreground, quality: quality, width: max(width, 0), height: max(height, 0), capturesStatusBarFrame: eligible && statusBar)
}

func shouldCaptureAmbientFrame(elapsedMs: Int64, intervalMs: Int64 = 400) -> Bool { elapsedMs >= max(intervalMs, 0) }