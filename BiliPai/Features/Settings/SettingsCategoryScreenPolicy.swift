import Foundation

/// 上游 settings/screen/SettingsCategoryScreen.kt 的 Swift 对照：设置分类屏参数（根分类、返回、强制单栏内容、各分类入口回调路由）。
struct SettingsCategoryScreenInput: Equatable {
    var category: SettingsRootCategory
    var forceSinglePaneContent: Bool = false
    var showsBackButton: Bool = true
}

func resolveSettingsCategoryScreenInput(category: SettingsRootCategory, forceSinglePaneContent: Bool) -> SettingsCategoryScreenInput {
    SettingsCategoryScreenInput(category: category, forceSinglePaneContent: forceSinglePaneContent, showsBackButton: true)
}

func shouldUseSinglePaneSettingsCategoryContent(forceSinglePaneContent: Bool, isWideLayout: Bool) -> Bool {
    forceSinglePaneContent || !isWideLayout
}

func resolveSettingsCategoryRootTitle(_ category: SettingsRootCategory) -> String {
    category.rawValue
}