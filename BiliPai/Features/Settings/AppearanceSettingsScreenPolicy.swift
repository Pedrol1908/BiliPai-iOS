import Foundation

/// 上游 settings/screen/AppearanceSettingsScreen.kt 的 Swift 对照：外观设置二级页（内容模式 AppearanceSettingsContentMode 两种：APPEARANCE 与 HOME；页面参数含设置 ViewModel、onBack、可选跳转图标设置与主题皮肤、contentMode 默认 APPEARANCE；顶部状态取设置状态；主页配置经 rememberSettingsHomeConfiguration 读取，有效液态玻璃由用户开关与 SDK 版本判定；切换语言挂起后弹重启对话框（标题/消息/确认三文案）；标题 APPEARANCE 取设置根分类 APPEARANCE_THEME 标题资源、HOME 取 appearance_home_and_dynamic_title；返回 common_back；底部内边距为导航栏内边距；主题角色配色目标、图标角色解析、对比度摘要、角色覆盖编辑器、MD3 取色滑条布局最小间距 72ms 与触感节流判定、重启应用、动态色预览、色板预览项、字体/字重/行高/阅读字号/UI 缩放/DPI 覆盖分段选项、DPI 覆盖副标题与显示度量摘要、显示 DPI 百分比计算（默认 100%）、字体选择器）。
let APPEARANCE_SETTINGS_SCREEN_SPEC_DEFAULT_APP_DPI_OVERRIDE_PERCENT = 100
let APPEARANCE_SETTINGS_SCREEN_SPEC_MD3_COLOR_PICKER_HAPTIC_MIN_INTERVAL_MS: Int64 = 72

enum AppearanceSettingsScreenSpecContentMode: String, CaseIterable {
    case appearance = "APPEARANCE"
    case home = "HOME"
}

struct AppearanceSettingsScreenSpecParams: Equatable {
    var contentMode: AppearanceSettingsScreenSpecContentMode = .appearance
    var hasNavigateToIconSettings: Bool = false
    var hasNavigateToThemeSkins: Bool = false
}

struct AppearanceSettingsScreenSpecMd3SliderLayout: Equatable {
    let horizontalPaddingDp: Float
    let verticalSpacingDp: Float
}

func resolveAppearanceSettingsScreenSpecTitleKey(contentMode: AppearanceSettingsScreenSpecContentMode) -> String {
    contentMode == .home ? "appearance_home_and_dynamic_title" : "APPEARANCE_THEME.title"
}

func resolveAppearanceSettingsScreenSpecLiquidGlassEnabled(userEnabled: Bool, sdkInt: Int) -> Bool {
    userEnabled && sdkInt >= 31
}

func shouldShowAppearanceSettingsScreenSpecRestartDialog(pendingLanguage: String?) -> Bool {
    guard let pendingLanguage = pendingLanguage else { return false }
    return !pendingLanguage.isEmpty
}

func resolveAppearanceSettingsScreenSpecRestartDialogKeys() -> (title: String, message: String, confirm: String) {
    ("app_language_restart_dialog_title", "app_language_restart_dialog_message", "app_language_restart_dialog_confirm")
}

func resolveAppearanceSettingsScreenSpecMd3SliderLayout() -> AppearanceSettingsScreenSpecMd3SliderLayout {
    AppearanceSettingsScreenSpecMd3SliderLayout(horizontalPaddingDp: 16, verticalSpacingDp: 12)
}

func shouldEmitAppearanceSettingsScreenSpecSelectionHaptic(nowMs: Int64, lastHapticMs: Int64) -> Bool {
    nowMs - lastHapticMs >= APPEARANCE_SETTINGS_SCREEN_SPEC_MD3_COLOR_PICKER_HAPTIC_MIN_INTERVAL_MS
}

func resolveAppearanceSettingsScreenSpecDisplayedAppDpiPercent(overridePercent: Int?, systemDpi: Int) -> Int {
    guard let overridePercent = overridePercent, overridePercent > 0, systemDpi > 0 else { return APPEARANCE_SETTINGS_SCREEN_SPEC_DEFAULT_APP_DPI_OVERRIDE_PERCENT }
    return Int((Double(systemDpi) * Double(overridePercent) / 100.0).rounded())
}

func resolveAppearanceSettingsScreenSpecDpiOverrideSubtitle(overridePercent: Int) -> String {
    overridePercent == APPEARANCE_SETTINGS_SCREEN_SPEC_DEFAULT_APP_DPI_OVERRIDE_PERCENT ? "默认" : String(overridePercent) + "%"
}

func resolveAppearanceSettingsScreenSpecSegmentOptionIds() -> [String] {
    ["FONT_SIZE", "FONT_WEIGHT", "LINE_HEIGHT", "READING_FONT_SIZE", "UI_SCALE", "DPI_OVERRIDE"]
}

func shouldKeepAppearanceSettingsScreenSpecBottomNavPadding(isFullscreen: Bool) -> Bool {
    !isFullscreen
}