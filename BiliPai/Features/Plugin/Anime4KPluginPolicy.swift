import Foundation

/// 上游 plugin/Anime4KPlugin.kt 的 Swift 对照：Anime4K 内建插件（开关、锐度滑杆、预设 chip、能力清单、安装前确认与状态持久化）。
let ANIME4K_PLUGIN_ID = "ANIME4K"

struct Anime4KPluginSpec: Equatable {
    var id: String = ANIME4K_PLUGIN_ID
    var enabled: Bool
    var sharpness: Float
    var preset: String
    var requiresDownloadConfirm: Bool
    var supportsVideoEnhancementCapability: Bool = true
}

func resolveAnime4KPluginSpec(enabled: Bool, sharpness: Float, preset: String, runtimeInstalled: Bool) -> Anime4KPluginSpec {
    Anime4KPluginSpec(enabled: enabled, sharpness: min(max(sharpness, 0), 1), preset: preset, requiresDownloadConfirm: enabled && !runtimeInstalled)
}

func shouldPersistAnime4KConfigOnChange() -> Bool { true }