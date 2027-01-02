import Foundation

/// 上游 settings/SettingsCardMotionPreview.kt 的 Swift 对照：卡片动效预览（本地示意场景展示开关作用，不启动播放器、不改真实页面转场状态）。
struct SettingsCardMotionPreviewSpec: Equatable {
    var enabled: Bool
    var progress: Float
    var sampleBlobPhaseRadians: Float
    var blurRadius: Float
    var startsRealPlayer: Bool = false
    var mutatesRealTransitionState: Bool = false
}

func resolveSettingsCardMotionPreviewSpec(enabled: Bool, progress: Float) -> SettingsCardMotionPreviewSpec {
    let clamped = min(max(progress, 0), 1)
    let phase = clamped * Float.pi * 2
    return SettingsCardMotionPreviewSpec(enabled: enabled, progress: clamped, sampleBlobPhaseRadians: phase, blurRadius: enabled ? 18 * clamped : 0)
}

func shouldActivateLocalCardMotionPreviewScene(enabled: Bool) -> Bool { enabled }