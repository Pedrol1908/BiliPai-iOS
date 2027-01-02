import Foundation

/// 上游 video/screen/VideoDetailPlatformEffectsHost.kt 的 Swift 对照：详情平台效果宿主（画中画参数与安全纵横比、Android 26+ 门槛、系统栏明暗图标、保持屏幕常亮）。
struct VideoDetailPlatformEffectsHostSpec: Equatable {
    var pipSupported: Bool
    var pipAspectRatioNumerator: Int
    var pipAspectRatioDenominator: Int
    var usesDarkStatusBarIcons: Bool
    var keepsScreenOn: Bool
    var appliesWindowInsets: Bool = true
}

func resolveVideoDetailPlatformEffectsHostSpec(sdkInt: Int, videoWidth: Int, videoHeight: Int, isPlaying: Bool, isFullscreen: Bool) -> VideoDetailPlatformEffectsHostSpec {
    let supported = sdkInt >= 26
    let ratio = resolveSafeAndroidPipAspectRatio(width: max(videoWidth, 1), height: max(videoHeight, 1))
    return VideoDetailPlatformEffectsHostSpec(pipSupported: supported, pipAspectRatioNumerator: ratio.0, pipAspectRatioDenominator: ratio.1, usesDarkStatusBarIcons: !isFullscreen, keepsScreenOn: isPlaying && isFullscreen)
}

func resolveSafeAndroidPipAspectRatio(width: Int, height: Int) -> (numerator: Int, denominator: Int) {
    let w = max(width, 1), h = max(height, 1)
    let gcd: Int = { var a = w, b = h; while b != 0 { let t = a % b; a = b; b = t }; return max(a, 1) }()
    return (w / gcd, h / gcd)
}

func shouldEnterPictureInPicture(supported: Bool, isPlaying: Bool, isFullscreen: Bool) -> Bool { supported && isPlaying && isFullscreen }