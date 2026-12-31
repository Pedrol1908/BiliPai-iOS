import Foundation

/// 上游 AppearanceUiPresetSegmentPolicy.kt 的 Swift 对照：界面风格分段选项。
enum AppearanceUiPresetSegmentPolicy {
    static func resolveThemeSelectionOptions(material3Label: String, miuixLabel: String) -> [(Int, String)] {
        [(0, material3Label), (1, miuixLabel)]
    }
}
