import Foundation

/// 上游 settings/LiquidGlassScenePreference.kt 的 Swift 对照：液态玻璃场景偏好（逐场景开关、预设与整体开关、保存与描述映射）。
struct LiquidGlassScenePreferenceSpec: Equatable {
    var sceneId: String
    var title: String
    var summary: String
    var enabled: Bool
    var globalEnabled: Bool
    var effectiveEnabled: Bool
    var canToggle: Bool
}

func resolveLiquidGlassScenePreferenceSpec(sceneId: String, title: String, summary: String, enabled: Bool, globalEnabled: Bool) -> LiquidGlassScenePreferenceSpec {
    LiquidGlassScenePreferenceSpec(sceneId: sceneId, title: title, summary: summary, enabled: enabled, globalEnabled: globalEnabled, effectiveEnabled: enabled && globalEnabled, canToggle: globalEnabled)
}

func resolveLiquidGlassSceneToggle(sceneId: String, current: [String: Bool], newValue: Bool) -> [String: Bool] {
    var next = current
    next[sceneId] = newValue
    return next
}

func resolveLiquidGlassScenesAllEnabled(_ preference: LiquidGlassScenePreferenceSpec) -> Bool { preference.effectiveEnabled }