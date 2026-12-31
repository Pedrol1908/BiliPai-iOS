import Foundation

/// 上游 video/playback/loader/PlaybackLoadPreferences.kt 的 Swift 对照：单次加载请求复用的播放偏好模型与蓝牙 Hi-Res 路由音质门控。
struct PlaybackLoadPreferences: Equatable {
    var storedQuality: Int = 0
    var autoHighestQuality: Bool = false
    var preferredAudioQuality: Int = AUDIO_QUALITY_AUTO
    var routeAudioQuality: Int = AUDIO_QUALITY_AUTO
    var videoCodec: String = ""
    var secondVideoCodec: String = ""
    var clickToPlay: Bool = false
    var isOnMobileNetwork: Bool = false
    var dataSaverMode: String = "OFF"
    var preferredPlaybackSpeed: Float = 1.0
}

func resolveAudioQualityForPlaybackLoad(preferredAudioQuality: Int, bluetoothHeadphoneHiResPolicyEnabled: Bool, resolveRouteAware: (Int, Bool) -> Int) -> Int {
    if !bluetoothHeadphoneHiResPolicyEnabled { return preferredAudioQuality }
    return resolveRouteAware(preferredAudioQuality, true)
}