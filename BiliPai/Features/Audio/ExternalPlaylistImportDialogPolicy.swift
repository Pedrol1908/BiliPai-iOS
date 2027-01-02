import Foundation

/// 上游 audio/screen/ExternalPlaylistImportDialog.kt 的 Swift 对照：外部歌单导入（收藏夹批量收藏间隔 300ms、进行中可停止且禁止关闭选择对话框）。
let FAVORITE_INTERVAL_MS: Int64 = 300

struct ExternalPlaylistImportDialogSpec: Equatable {
    var playlistName: String
    var matchedCount: Int
    var isFavoriting: Bool
    var canDismissFavoritePicker: Bool
    var canStopFavoriting: Bool
    var canConfirmImport: Bool
}

func resolveExternalPlaylistImportDialogSpec(playlistName: String, matchedCount: Int, foldersLoaded: Bool, isLoading: Bool, isFavoriting: Bool) -> ExternalPlaylistImportDialogSpec {
    ExternalPlaylistImportDialogSpec(playlistName: playlistName, matchedCount: max(matchedCount, 0), isFavoriting: isFavoriting, canDismissFavoritePicker: !isFavoriting && foldersLoaded && !isLoading, canStopFavoriting: isFavoriting, canConfirmImport: !isLoading && !isFavoriting && matchedCount > 0)
}