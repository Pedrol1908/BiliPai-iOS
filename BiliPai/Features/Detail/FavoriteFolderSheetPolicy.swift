import Foundation

/// 上游 video/ui/components/FavoriteFolderSheet.kt 的 Swift 对照：收藏夹选择弹窗（文件夹列表、当前选中、新建入口、保存确认与私密标志）。
struct FavoriteFolderSheetSpec: Equatable {
    var visible: Bool
    var folders: [String]
    var selectedFolder: String?
    var isLoading: Bool
    var error: String?
    var showsCreateEntry: Bool = true
    var canSave: Bool
}

func resolveFavoriteFolderSheetSpec(visible: Bool, folders: [String], selectedFolder: String?, isLoading: Bool, error: String?, hasPrivateFolder: Bool) -> FavoriteFolderSheetSpec {
    let trimmed = error?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    let selection = selectedFolder.flatMap { folders.contains($0) ? $0 : nil }
    return FavoriteFolderSheetSpec(visible: visible, folders: folders, selectedFolder: selection, isLoading: isLoading, error: trimmed.isEmpty ? nil : trimmed, showsCreateEntry: !hasPrivateFolder || folders.contains(where: { !$0.isEmpty }), canSave: selection != nil && !isLoading)
}

func resolveFavoriteFolderSelection(current: String?, tapped: String, folders: [String]) -> String? {
    folders.contains(tapped) ? tapped : current
}