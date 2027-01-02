import Foundation

/// 上游 settings/SettingsOptionPreviewThumb.kt 的 Swift 对照：设置选项 44x30 装饰小样（信息流列数、标签模式、顶栏顺序/折叠、字号/密度、子项与图标风格编号范围）。
enum SettingsOptionPreviewKind: String, Equatable, CaseIterable {
    case feed = "FEED"
    case labels = "LABELS"
    case headerOrder = "HEADER_ORDER"
    case headerCollapse = "HEADER_COLLAPSE"
    case typography = "TYPOGRAPHY"
    case density = "DENSITY"
    case choice = "CHOICE"
    case uiPreset = "UI_PRESET"
    case themeStyle = "THEME_STYLE"
    case listItem = "LIST_ITEM"
    case iconChip = "ICON_CHIP"
}

struct SettingsOptionPreviewSpec: Equatable {
    var kind: SettingsOptionPreviewKind
    var widthDp: Int = 44
    var heightDp: Int = 30
    var mode: Int
    var feedColumns: Int
    var horizontalCards: Bool
    var searchFirst: Bool
    var searchVisible: Bool
    var tabsVisible: Bool
    var scale: Float
    var miuix: Bool
}

func clampSettingsOptionPreviewColumns(_ columns: Int) -> Int {
    if columns == 0 { return 0 }
    return min(max(columns, 1), 6)
}

func clampSettingsOptionPreviewMode(kind: SettingsOptionPreviewKind, mode: Int) -> Int {
    switch kind {
    case .listItem: return min(max(mode, 0), 2)
    case .iconChip: return min(max(mode, 0), 4)
    default: return min(max(mode, 0), 2)
    }
}

func resolveSettingsOptionPreviewSpec(kind: SettingsOptionPreviewKind, mode: Int, columns: Int, horizontalCards: Bool, searchFirst: Bool, searchVisible: Bool, tabsVisible: Bool, scale: Float, miuix: Bool) -> SettingsOptionPreviewSpec {
    SettingsOptionPreviewSpec(kind: kind, mode: clampSettingsOptionPreviewMode(kind: kind, mode: mode), feedColumns: clampSettingsOptionPreviewColumns(columns), horizontalCards: horizontalCards && kind == .feed, searchFirst: searchFirst, searchVisible: searchVisible, tabsVisible: tabsVisible, scale: min(max(scale, 0.8), 1.4), miuix: miuix)
}