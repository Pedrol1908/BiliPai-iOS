import Foundation

/// 上游 settings/HapticScenePreference.kt 的 Swift 对照：触感场景偏好（逐场景开关、FlowRow 标签、描述映射、保存与全局开关联动）。
struct HapticScenePreferenceSpec: Equatable {
    var sceneId: String
    var title: String
    var description: String
    var enabled: Bool
    var globalEnabled: Bool
    var effectiveEnabled: Bool
    var canToggle: Bool
}

func resolveHapticScenePreferenceSpec(sceneId: String, title: String, description: String, enabled: Bool, globalEnabled: Bool) -> HapticScenePreferenceSpec {
    HapticScenePreferenceSpec(sceneId: sceneId, title: title, description: description, enabled: enabled, globalEnabled: globalEnabled, effectiveEnabled: enabled && globalEnabled, canToggle: globalEnabled)
}

func resolveHapticSceneToggle(sceneId: String, current: [String: Bool], newValue: Bool) -> [String: Bool] {
    var next = current
    next[sceneId] = newValue
    return next
}

func resolveHapticScenesEffective(_ scenes: [(sceneId: String, enabled: Bool)], globalEnabled: Bool) -> [String] {
    globalEnabled ? scenes.filter { $0.enabled }.map { $0.sceneId } : []
}