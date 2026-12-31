import Foundation

/// 上游 AudioBarReturnPolicy.kt 的 Swift 对照：退出视频时是否激活音频条。
enum AudioBarReturnPolicy {
    static func shouldActivateAudioBarOnVideoExit(barEnabled: Bool, hasVideoIdentity: Bool, isLive: Bool, isMiniOrPip: Bool, isNavigatingToVideo: Bool, inAppMiniPlayerEnabled: Bool = false, stopPlaybackOnExit: Bool = false) -> Bool {
        barEnabled && hasVideoIdentity && !isLive && !isMiniOrPip && !isNavigatingToVideo && !(inAppMiniPlayerEnabled && !stopPlaybackOnExit)
    }
}