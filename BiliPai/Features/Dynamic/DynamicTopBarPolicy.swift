import Foundation

/// 上游 dynamic/components/DynamicTopBar.kt 的 Swift 对照：动态页显示模式（5 种布局、横排用户列表/固定侧栏/右对齐/抽屉判定与中文标签）。
enum DynamicDisplayModeSpec: String, Equatable, CaseIterable {
    case sidebar = "SIDEBAR"
    case sidebarRight = "SIDEBAR_RIGHT"
    case horizontal = "HORIZONTAL"
    case drawerLeft = "DRAWER_LEFT"
    case drawerRight = "DRAWER_RIGHT"
}

func isDynamicDisplayModeHorizontalUserList(_ mode: DynamicDisplayModeSpec) -> Bool { mode == .horizontal }
func isDynamicDisplayModeFixedSidebar(_ mode: DynamicDisplayModeSpec) -> Bool { mode == .sidebar || mode == .sidebarRight }
func isDynamicDisplayModeRightAligned(_ mode: DynamicDisplayModeSpec) -> Bool { mode == .sidebarRight || mode == .drawerRight }
func isDynamicDisplayModeDrawer(_ mode: DynamicDisplayModeSpec) -> Bool { mode == .drawerLeft || mode == .drawerRight }

func resolveDynamicDisplayModeLabel(_ mode: DynamicDisplayModeSpec) -> String {
    switch mode {
    case .sidebar: return "左侧竖条"
    case .sidebarRight: return "右侧竖条"
    case .horizontal: return "顶部横条"
    case .drawerLeft: return "左侧抽屉"
    case .drawerRight: return "右侧抽屉"
    }
}

struct DynamicTopBarSpec: Equatable {
    var mode: DynamicDisplayModeSpec
    var usesHorizontalUserList: Bool
    var usesFixedSidebar: Bool
    var isRightAligned: Bool
    var isDrawer: Bool
    var showsTabs: Bool
}

func resolveDynamicTopBarSpec(mode: DynamicDisplayModeSpec, showsTabs: Bool) -> DynamicTopBarSpec {
    DynamicTopBarSpec(mode: mode, usesHorizontalUserList: isDynamicDisplayModeHorizontalUserList(mode), usesFixedSidebar: isDynamicDisplayModeFixedSidebar(mode), isRightAligned: isDynamicDisplayModeRightAligned(mode), isDrawer: isDynamicDisplayModeDrawer(mode), showsTabs: showsTabs && mode == .horizontal)
}