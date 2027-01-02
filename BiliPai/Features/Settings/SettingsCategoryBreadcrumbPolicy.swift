import Foundation

/// 上游 settings/screen/SettingsCategoryBreadcrumb.kt 的 Swift 对照：Miuix 设置的分类面包屑（设置 / 分类标题），仅 Miuix 风格显示。
struct SettingsBreadcrumbItem: Equatable {
    var path: String
    var text: String
}

func shouldShowSettingsCategoryBreadcrumb(uiStyle: String) -> Bool {
    uiStyle.lowercased() == "miuix"
}

func resolveSettingsCategoryBreadcrumbItems(categoryTitle: String, settingsTitle: String = "设置") -> [SettingsBreadcrumbItem] {
    [SettingsBreadcrumbItem(path: "settings", text: settingsTitle), SettingsBreadcrumbItem(path: "category", text: categoryTitle)]
}

func settingsBreadcrumbClickOpensSettingsHome(index: Int) -> Bool { index == 0 }

func settingsCategoryBreadcrumbTitle(categoryTitle: String, isMiuix: Bool) -> String? {
    if !isMiuix { return nil }
    let trimmed = categoryTitle.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
}