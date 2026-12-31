import Foundation

/// 上游 VideoEnhancementSessionPolicy.kt 的 Swift 对照：画质增强跨视频记忆配置策略。
struct Anime4KConfigState: Equatable { var rememberAcrossVideos: Bool = false; var rememberedEnabled: Bool = false }

enum VideoEnhancementSessionPolicy {
    static func resolveInitialVideoEnhancementEnabled(pluginEnabled: Bool, config: Anime4KConfigState) -> Bool {
        pluginEnabled && config.rememberAcrossVideos && config.rememberedEnabled
    }

    static func resolveConfigAfterVideoEnhancementToggle(config: Anime4KConfigState, enabled: Bool) -> Anime4KConfigState {
        guard config.rememberAcrossVideos else { return config }
        var copy = config; copy.rememberedEnabled = enabled; return copy
    }

    static func resolveConfigAfterRememberAcrossVideosChange(config: Anime4KConfigState, rememberAcrossVideos: Bool, currentVideoEnabled: Bool) -> Anime4KConfigState {
        var copy = config
        copy.rememberAcrossVideos = rememberAcrossVideos
        copy.rememberedEnabled = rememberAcrossVideos ? currentVideoEnabled : false
        return copy
    }

    static func shouldConfirmRememberAcrossVideosChange(currentValue: Bool, requestedValue: Bool) -> Bool {
        !currentValue && requestedValue
    }
}