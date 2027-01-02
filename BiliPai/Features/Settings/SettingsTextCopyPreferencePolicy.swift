import Foundation

/// 上游 settings/SettingsTextCopyPreference.kt 的 Swift 对照：全局文字点击复制偏好项锚点、默认值与摘要。
struct SettingsTextCopyPreferenceSpec: Equatable {
    var settingId: String = "animation.global_text_tap_copy_enabled"
    var title: String = "全局文字点击复制"
    var summary: String = "点击界面中的文字即可复制内容；默认关闭"
    var defaultValue: Bool = false
    var iconRole: String = "COPY_TEXT"
}

func resolveSettingsTextCopyPreferenceSpec() -> SettingsTextCopyPreferenceSpec { SettingsTextCopyPreferenceSpec() }

func resolveSettingsTextCopyEnabled(_ stored: Bool?) -> Bool { stored ?? false }
func toggledSettingsTextCopyEnabled(_ current: Bool) -> Bool { !current }