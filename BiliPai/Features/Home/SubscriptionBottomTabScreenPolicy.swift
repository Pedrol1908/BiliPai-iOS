import Foundation

/// 上游 home/subscription/SubscriptionBottomTabScreen.kt 的 Swift 对照：订阅底栏页（顶栏动作搜索/新建/文件夹/编辑/全已读/刷新、编辑模式多选与批量操作）。
struct SubscriptionBottomTabScreenSpec: Equatable {
    var isEditMode: Bool
    var selectedCount: Int
    var canSearch: Bool = true
    var canAdd: Bool = true
    var canOpenFolders: Bool = true
    var canMarkAllRead: Bool
    var canBatchDelete: Bool
    var showsTopBar: Bool = true
}

func resolveSubscriptionBottomTabScreenSpec(isEditMode: Bool, itemCount: Int, selectedCount: Int, unreadCount: Int) -> SubscriptionBottomTabScreenSpec {
    SubscriptionBottomTabScreenSpec(isEditMode: isEditMode, selectedCount: isEditMode ? min(max(selectedCount, 0), max(itemCount, 0)) : 0, canMarkAllRead: itemCount > 0 && unreadCount > 0, canBatchDelete: isEditMode && selectedCount > 0)
}

func shouldExitSubscriptionEditModeOnBack(isEditMode: Bool) -> Bool { isEditMode }
func shouldToggleSubscriptionSelection(currentlySelected: Bool) -> Bool { !currentlySelected }