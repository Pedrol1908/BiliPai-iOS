import Foundation

/// 上游 settings/screen/TipsSettingsScreen.kt 的 Swift 对照：使用小贴士页（标题 tips_title、返回 common_back、底部安全区叠加 32dp；基础贴士 4 条（全屏手势→播放设置并定位 PLAYBACK_FULLSCREEN、上滑、震动、搜索并定位搜索页）与隐藏贴士 6 条（跳过头、旋转、小窗、手势开关、两条折叠）及进阶贴士 4 条（赞助屏蔽→内置插件设置、标签、礼物、链接→权限设置）；含动作项的贴士通过 SettingsSearchFocusController.submit(target, focusId 或 key) 预置搜索焦点再导航；配方引导开关读取 settings recipe guides 首帧默认开启；图标按 iconGlyphs 双风格选择资源；分组使用 AppPreferenceSectionTitle 与开关偏好项）。
let TIPS_SCREEN_TITLE_RESOURCE = "tips_title"
let TIPS_SCREEN_BACK_RESOURCE = "common_back"
let TIPS_SCREEN_BOTTOM_EXTRA_PADDING_DP: Float = 32
let TIPS_RECIPE_GUIDES_DEFAULT_ENABLED = true

struct TipEntrySpec: Equatable {
    let titleResource: String
    let contentResource: String
    let actionLabelResource: String?
    let containerTarget: String?
}

func resolveBasicTipsEntriesSpec() -> [TipEntrySpec] {
    [
        TipEntrySpec(titleResource: "tips_01_title", contentResource: "tips_01_content", actionLabelResource: "tips_action_fullscreen_gestures", containerTarget: "PlaybackSettings"),
        TipEntrySpec(titleResource: "tips_02_title", contentResource: "tips_02_content", actionLabelResource: nil, containerTarget: nil),
        TipEntrySpec(titleResource: "tips_03_title", contentResource: "tips_03_content", actionLabelResource: nil, containerTarget: nil),
        TipEntrySpec(titleResource: "tips_04_title", contentResource: "tips_04_content", actionLabelResource: "tips_action_try_search", containerTarget: "Search")
    ]
}

func resolveHiddenTipsEntriesSpec() -> [TipEntrySpec] {
    [
        TipEntrySpec(titleResource: "tips_05_title", contentResource: "tips_05_content", actionLabelResource: "tips_action_playback_settings", containerTarget: "PlaybackSettings"),
        TipEntrySpec(titleResource: "tips_06_title", contentResource: "tips_06_content", actionLabelResource: "tips_action_fullscreen_gestures", containerTarget: "PlaybackSettings"),
        TipEntrySpec(titleResource: "tips_07_title", contentResource: "tips_07_content", actionLabelResource: "tips_action_mini_background", containerTarget: "PlaybackSettings"),
        TipEntrySpec(titleResource: "tips_08_title", contentResource: "tips_08_content", actionLabelResource: "tips_action_gesture_toggles", containerTarget: "PlaybackSettings"),
        TipEntrySpec(titleResource: "tips_13_title", contentResource: "tips_13_content", actionLabelResource: nil, containerTarget: nil),
        TipEntrySpec(titleResource: "tips_14_title", contentResource: "tips_14_content", actionLabelResource: nil, containerTarget: nil)
    ]
}

func resolveAdvancedTipsEntriesSpec() -> [TipEntrySpec] {
    [
        TipEntrySpec(titleResource: "tips_09_title", contentResource: "tips_09_content", actionLabelResource: "tips_action_sponsor_block", containerTarget: "BuiltinPluginSettings(SPONSOR_BLOCK)"),
        TipEntrySpec(titleResource: "tips_10_title", contentResource: "tips_10_content", actionLabelResource: nil, containerTarget: nil),
        TipEntrySpec(titleResource: "tips_11_title", contentResource: "tips_11_content", actionLabelResource: nil, containerTarget: nil),
        TipEntrySpec(titleResource: "tips_12_title", contentResource: "tips_12_content", actionLabelResource: "tips_action_permissions_links", containerTarget: "PermissionSettings")
    ]
}

func resolveTipsActionNavigationSpec(titleResource: String) -> String {
    switch titleResource {
    case "tips_01_title": return "PlaybackSettings#PLAYBACK_FULLSCREEN"
    case "tips_04_title": return "Search"
    case "tips_05_title": return "PlaybackSettings#PLAYBACK_INTERACTION"
    case "tips_06_title": return "PlaybackSettings#PLAYBACK_FULLSCREEN"
    case "tips_07_title": return "PlaybackSettings#PLAYBACK_MINI_PLAYER"
    case "tips_08_title": return "PlaybackSettings#PLAYBACK_INTERACTION"
    case "tips_09_title": return "BuiltinPluginSettings(SPONSOR_BLOCK)"
    case "tips_12_title": return "PermissionSettings"
    default: return "none"
    }
}

func shouldShowTipsActionLabelSpec(entry: TipEntrySpec) -> Bool {
    entry.actionLabelResource != nil
}

func resolveTipsBottomPaddingSpec(navigationBottom: Float) -> Float {
    navigationBottom + TIPS_SCREEN_BOTTOM_EXTRA_PADDING_DP
}

func resolveTipsRecipeGuidesEnabledSpec(initialValue: Bool?) -> Bool {
    initialValue ?? TIPS_RECIPE_GUIDES_DEFAULT_ENABLED
}

func resolveTipsTotalEntryCountSpec() -> Int {
    resolveBasicTipsEntriesSpec().count + resolveHiddenTipsEntriesSpec().count + resolveAdvancedTipsEntriesSpec().count
}