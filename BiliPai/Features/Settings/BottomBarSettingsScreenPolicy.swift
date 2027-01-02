import Foundation

/// 上游 settings/screen/BottomBarSettingsScreen.kt 的 Swift 对照：导航设置（13 个底栏项与默认可删标记、10 个顶栏项与默认 5 项）。
struct BottomBarTabConfigSpec: Equatable {
    let id: String
    let isDefault: Bool
}

struct TopTabConfigSpec: Equatable {
    let id: String
    let fixedVisible: Bool
}

let BOTTOM_BAR_TAB_CONFIGS_SPEC: [BottomBarTabConfigSpec] = [
    BottomBarTabConfigSpec(id: "HOME", isDefault: true),
    BottomBarTabConfigSpec(id: "DYNAMIC", isDefault: true),
    BottomBarTabConfigSpec(id: "STORY", isDefault: false),
    BottomBarTabConfigSpec(id: "HISTORY", isDefault: true),
    BottomBarTabConfigSpec(id: "LISTEN_VIDEO", isDefault: true),
    BottomBarTabConfigSpec(id: "PROFILE", isDefault: true),
    BottomBarTabConfigSpec(id: "FAVORITE", isDefault: false),
    BottomBarTabConfigSpec(id: "FAVORITE_SUBSCRIBED", isDefault: false),
    BottomBarTabConfigSpec(id: "SUBSCRIPTIONS", isDefault: false),
    BottomBarTabConfigSpec(id: "LIVE", isDefault: false),
    BottomBarTabConfigSpec(id: "WATCHLATER", isDefault: false),
    BottomBarTabConfigSpec(id: "SETTINGS", isDefault: false),
    BottomBarTabConfigSpec(id: "PLUGINS", isDefault: false),
]

let TOP_TAB_CONFIGS_SPEC: [TopTabConfigSpec] = [
    TopTabConfigSpec(id: "RECOMMEND", fixedVisible: false),
    TopTabConfigSpec(id: "FOLLOW", fixedVisible: false),
    TopTabConfigSpec(id: "POPULAR", fixedVisible: false),
    TopTabConfigSpec(id: "LIVE", fixedVisible: false),
    TopTabConfigSpec(id: "ANIME", fixedVisible: false),
    TopTabConfigSpec(id: "GAME", fixedVisible: false),
    TopTabConfigSpec(id: "PARTITION", fixedVisible: false),
    TopTabConfigSpec(id: "KNOWLEDGE", fixedVisible: false),
    TopTabConfigSpec(id: "TECH", fixedVisible: false),
    TopTabConfigSpec(id: "SUBSCRIPTIONS", fixedVisible: false),
]

let DEFAULT_TOP_TAB_IDS_SPEC: [String] = ["RECOMMEND", "FOLLOW", "POPULAR", "LIVE", "GAME"]

func resolveBottomBarTabConfigSpec(id: String) -> BottomBarTabConfigSpec? {
    BOTTOM_BAR_TAB_CONFIGS_SPEC.first { $0.id == id }
}

func resolveTopTabConfigSpec(id: String) -> TopTabConfigSpec? {
    TOP_TAB_CONFIGS_SPEC.first { $0.id == id }
}

func shouldAllowRemovingBottomBarTabSpec(id: String) -> Bool {
    guard let config = resolveBottomBarTabConfigSpec(id: id) else { return false }
    return !config.isDefault
}