import Foundation

/// 上游 settings/ui/SettingsGlassChoicePopup.kt 的 Swift 对照：设置页玻璃选择弹窗宿主（玻璃不可用直接渲染内容；独立底栏避让默认 0）。
struct SettingsGlassChoicePopupConfig: Equatable {
    var usesGlassHost: Bool
    var bottomInsetDp: Float = 0
    var usesIndependentBottomBarAvoidance: Bool = true
    var sharesTuningWithCommonHost: Bool = true
}

func resolveSettingsGlassChoicePopupConfig(glassAvailable: Bool, bottomInsetDp: Float = 0) -> SettingsGlassChoicePopupConfig {
    SettingsGlassChoicePopupConfig(usesGlassHost: glassAvailable, bottomInsetDp: max(bottomInsetDp, 0), usesIndependentBottomBarAvoidance: true, sharesTuningWithCommonHost: true)
}

func shouldProvideGlassPopupHost(glassAvailable: Bool) -> Bool { glassAvailable }