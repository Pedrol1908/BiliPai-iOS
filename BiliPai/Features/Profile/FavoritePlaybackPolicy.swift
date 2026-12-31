import Foundation

/// 上游 FavoritePlaybackPolicy.kt 的 Swift 对照：收藏夹外部播放列表构建与翻页/使用条件。
struct FavoritePlaybackVideo: Equatable {
    var isCollectionResource: Bool = false
    var bvid: String = ""
    var title: String = ""
    var pic: String = ""
    var ownerName: String = ""
    var ownerFace: String = ""
    var duration: Int = 0
}

struct FavoritePlaylistItem: Equatable {
    var bvid: String = ""
    var title: String = ""
    var cover: String = ""
    var owner: String = ""
    var ownerFace: String = ""
    var duration: Int64 = 0
}

struct FavoriteExternalPlaylist: Equatable {
    let playlistItems: [FavoritePlaylistItem]
    let startIndex: Int
}

enum FavoritePlaybackPolicy {
    static func shouldLoadNextFavoritePlaybackPage(hasMore: Bool, pageItemCount: Int) -> Bool {
        hasMore && pageItemCount > 0
    }

    static func buildExternalPlaylistFromFavorite(items: [FavoritePlaybackVideo], clickedBvid: String? = nil) -> FavoriteExternalPlaylist? {
        let playableItems = items.filter { !$0.isCollectionResource && !$0.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        if playableItems.isEmpty { return nil }
        let playlistItems = playableItems.map { video in
            FavoritePlaylistItem(bvid: video.bvid, title: video.title, cover: video.pic, owner: video.ownerName, ownerFace: video.ownerFace, duration: Int64(video.duration))
        }
        var startIndex = 0
        if let clicked = clickedBvid, !clicked.isEmpty, let index = playableItems.firstIndex(where: { $0.bvid == clicked }) {
            startIndex = index
        }
        return FavoriteExternalPlaylist(playlistItems: playlistItems, startIndex: startIndex)
    }

    static func shouldUseFavoriteExternalPlaylist(hasFavoriteViewModel: Bool, isFavoriteDetail: Bool) -> Bool {
        hasFavoriteViewModel || isFavoriteDetail
    }
}