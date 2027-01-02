import Foundation

/// 上游 video/state/VideoDetailPlayerFactory.kt 的 Swift 对照：详情播放器统一默认策略（媒体音频属性、音频焦点、拔耳机自动暂停、快速 Seek、唤醒锁模式、解码器诊断与缓存）。
struct VideoDetailPlayerFactorySpec: Equatable {
    var appliesMediaAudioAttributes: Bool = true
    var pausesOnHeadphoneUnplug: Bool = true
    var appliesFastSeek: Bool
    var wakeMode: Int
    var handleAudioFocusByPolicy: Bool
    var usesDynamicScheduling: Bool = true
    var usesDecoderPreference: Bool = true
    var usesDecoderDiagnostics: Bool = true
}

func resolveVideoDetailPlayerFactorySpec(applyFastSeek: Bool = true, wakeMode: Int, dataSaverEnabled: Bool) -> VideoDetailPlayerFactorySpec {
    VideoDetailPlayerFactorySpec(appliesFastSeek: applyFastSeek, wakeMode: wakeMode, handleAudioFocusByPolicy: !dataSaverEnabled)
}

func resolveVideoDetailPlayerWakeMode(keepScreenOn: Bool, isAudioOnly: Bool) -> Int {
    if isAudioOnly { return 0 }
    return keepScreenOn ? 1 : 0
}

func shouldPauseVideoDetailPlayerOnHeadphoneUnplug() -> Bool { true }