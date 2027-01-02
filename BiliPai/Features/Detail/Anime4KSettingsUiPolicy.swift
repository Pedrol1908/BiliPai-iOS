import Foundation

/// 上游 video/ui/components/Anime4KSettingsUi.kt 的 Swift 对照：Anime4K 画质增强设置（算法选项、预设标签、FSR 锐度滑杆步数取整、旁路原因提示）。
struct Anime4KSettingsUiSpec: Equatable {
    var algorithm: String
    var presets: [String]
    var selectedPreset: String
    var sharpnessValue: Float
    var sharpnessSliderSteps: Int = 9
    var bypassReason: String?
}

func resolveAnime4KSharpnessSliderValue(_ value: Float, steps: Int = 9) -> Float {
    let stepCount = max(steps, 1)
    let clamped = min(max(value, 0), 1)
    return (clamped * Float(stepCount)).rounded() / Float(stepCount)
}

func resolveAnime4KSettingsUiSpec(algorithm: String, presets: [String], selectedPreset: String, sharpness: Float, bypassReason: String?, availableAlgorithms: [String]) -> Anime4KSettingsUiSpec {
    let chosen = availableAlgorithms.contains(algorithm) ? algorithm : (availableAlgorithms.first ?? algorithm)
    let preset = presets.contains(selectedPreset) ? selectedPreset : (presets.first ?? selectedPreset)
    return Anime4KSettingsUiSpec(algorithm: chosen, presets: presets, selectedPreset: preset, sharpnessValue: resolveAnime4KSharpnessSliderValue(sharpness), bypassReason: bypassReason)
}

func shouldShowAnime4KBypassNotice(_ reason: String?) -> Bool {
    !(reason?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
}