import Foundation

/// 上游 video/screen/VideoDetailFavoriteFolderOverlayAdapter.kt 的 Swift 对照：详情收藏夹浮层仅可见时订阅并显示文件夹/加载/选中/保存状态。
struct FavoriteFolderOverlayState: Equatable {
    var folders: [String] = []
    var isLoading: Bool = false
    var selectedFolderIds: Set<Int64> = []
    var isSaving: Bool = false
}

func shouldShowFavoriteFolderOverlay(visible: Bool) -> Bool { visible }

func canSaveFavoriteFolderSelection(_ state: FavoriteFolderOverlayState) -> Bool {
    !state.isLoading && !state.isSaving
}

func toggledFavoriteFolderSelection(_ state: FavoriteFolderOverlayState, folderId: Int64) -> Set<Int64> {
    var selection = state.selectedFolderIds
    if selection.contains(folderId) { selection.remove(folderId) } else { selection.insert(folderId) }
    return selection
}