import Foundation

/// 上游 plugin/GamepadControlSettings.kt 的 Swift 对照：插件中心复用「设置 → 手柄控制」完整设置体，主开关由设置页统一管理。
enum GamepadControlSettingsPolicy {
    static let showMasterSwitch = false
    static let reusesFullSettingsBody = true

    static func resolveBodyConfig() -> (showMasterSwitch: Bool, reuseFullSettingsBody: Bool) {
        (showMasterSwitch: showMasterSwitch, reuseFullSettingsBody: reusesFullSettingsBody)
    }
}