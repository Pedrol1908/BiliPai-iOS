import Foundation

/// 上游 VideoFavoriteActionPolicy.kt 的 Swift 对照：收藏点击入口与长按动作分流。
enum VideoFavoriteEntryPoint: Equatable { case fullscreenOverlay, detailActionRow, bottomInputBar, audioMode }
enum VideoFavoriteAction: Equatable { case toggleFavorite, openFavoriteFolders }

enum VideoFavoriteActionPolicy {
    static func resolveVideoFavoriteAction(entryPoint: VideoFavoriteEntryPoint, isLongPress: Bool, quickSaveDefaultFolder: Bool) -> VideoFavoriteAction {
        if isLongPress { return .openFavoriteFolders }
        if entryPoint == .audioMode { return .openFavoriteFolders }
        if quickSaveDefaultFolder { return .toggleFavorite }
        return .openFavoriteFolders
    }
}