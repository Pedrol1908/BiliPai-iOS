import Foundation

/// 上游 settings/SettingsSelectionComponents.kt 的 Swift 对照：设置单选偏好项标题（截断全角冒号前部分）、选项映射与共享前导内容槽。
func resolveSettingsSingleChoiceTitle(_ title: String) -> String {
    let separator = "："
    if let range = title.range(of: separator) { return String(title[..<range.lowerBound]) }
    return title
}

func resolveSettingsChoiceLabel(_ label: String, fallback: String = "") -> String {
    let trimmed = label.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? fallback : trimmed
}

struct SettingsChoiceOptionSpec<T: Equatable>: Equatable {
    var value: T
    var label: String
    var description: String? = nil
}

func mapSettingsChoiceOptions<T: Equatable>(_ options: [SettingsChoiceOptionSpec<T>]) -> [(value: T, label: String, description: String?)] {
    options.map { ($0.value, resolveSettingsChoiceLabel($0.label), $0.description) }
}

func shouldShowSettingsChoiceLeadingContent(hasLeadingContent: Bool) -> Bool { hasLeadingContent }

func resolveSettingsChoiceSelectedValue<T: Equatable>(selectedValue: T?, options: [SettingsChoiceOptionSpec<T>]) -> T? {
    guard let selected = selectedValue else { return nil }
    return options.contains { $0.value == selected } ? selected : nil
}