import Foundation

struct FavUpper: Codable {
    let mid: FlexibleInt?
    let name: String?
    let face: String?
}

struct FavCntInfo: Codable {
    let play: FlexibleInt?
    let danmaku: FlexibleInt?
    let collect: FlexibleInt?
}

struct FavMedia: Codable, Identifiable {
    var id: String { bvid ?? "\(aid?.value ?? 0)" }
    let bvid: String?
    let aid: FlexibleInt?
    let title: String?
    let cover: String?
    let duration: FlexibleInt?
    let upper: FavUpper?
    let cnt_info: FavCntInfo?
    let pubtime: FlexibleInt?

    func toFeedItem() -> FeedItem {
        FeedItem(bvid: bvid, aid: aid, cid: nil, title: title, pic: cover, desc: nil,
                 duration: duration, pubdate: pubtime,
                 owner: Owner(mid: upper?.mid, name: upper?.name, face: upper?.face),
                 stat: VideoStat(view: cnt_info?.play, danmaku: cnt_info?.danmaku, reply: nil, like: nil, coin: nil, favorite: cnt_info?.collect, share: nil))
    }
}

struct FavMediaPayload: Codable {
    let medias: [FavMedia]?
    let has_more: FlexibleInt?
}

struct FavFolderListPayload: Codable {
    let count: FlexibleInt?
    let list: [FavoriteFolder]?
}

extension BiliAPI {
    func favoriteMedias(folderID: Int, page: Int = 1, order: String = "mtime") async throws -> (items: [FeedItem], hasMore: Bool) {
        let payload: FavMediaPayload = try await transport.request("/x/v3/fav/resource/list", params: [
            ("media_id", "\(folderID)"), ("pn", "\(page)"), ("ps", "20"), ("platform", "web"), ("order", order)
        ])
        return ((payload.medias ?? []).map { $0.toFeedItem() }, (payload.has_more?.value ?? 0) != 0)
    }

    /// 创建收藏夹（上游 createFavFolder / x/v3/fav/folder/add）
    @discardableResult
    func createFavoriteFolder(title: String, intro: String = "", privacy: Int = 0) async throws -> EmptyPayload {
        try await transport.postForm("/x/v3/fav/folder/add", params: [
            ("title", title), ("intro", intro), ("privacy", "\(privacy)"), ("cover", ""),
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 编辑收藏夹（上游 editFavFolder / x/v3/fav/folder/edit）
    @discardableResult
    func editFavoriteFolder(mediaID: Int, title: String, intro: String = "", privacy: Int = 0) async throws -> EmptyPayload {
        try await transport.postForm("/x/v3/fav/folder/edit", params: [
            ("media_id", "\(mediaID)"), ("title", title), ("intro", intro), ("privacy", "\(privacy)"), ("cover", ""),
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 删除收藏夹（上游 deleteFavFolders / x/v3/fav/folder/del）
    @discardableResult
    func deleteFavoriteFolders(mediaIDs: [Int]) async throws -> EmptyPayload {
        try await transport.postForm("/x/v3/fav/folder/del", params: [
            ("media_ids", mediaIDs.map(String.init).joined(separator: ",")), ("platform", "web"),
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 批量取消收藏资源（上游 batchDelFavResource / x/v3/fav/resource/batch-del）
    @discardableResult
    func removeFavoriteResources(folderID: Int, aid: Int) async throws -> EmptyPayload {
        try await transport.postForm("/x/v3/fav/resource/batch-del", params: [
            ("media_id", "\(folderID)"), ("resources", "\(aid):2"),
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 批量取消收藏资源，resources 为逗号分隔的 aid:2 列表
    @discardableResult
    func removeFavoriteResources(folderID: Int, resources: String) async throws -> EmptyPayload {
        try await transport.postForm("/x/v3/fav/resource/batch-del", params: [
            ("media_id", "\(folderID)"), ("resources", resources),
            ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 收藏的收藏夹列表（上游 getCollectedFavFolders / x/v3/fav/folder/collected/list）
    func collectedFavoriteFolders(uid: Int, page: Int = 1) async throws -> [FavoriteFolder] {
        let payload: FavFolderListPayload = try await transport.request("/x/v3/fav/folder/collected/list", params: [
            ("up_mid", "\(uid)"), ("pn", "\(page)"), ("ps", "20"), ("platform", "web")
        ])
        return payload.list ?? []
    }

    /// 收藏/订阅他人收藏夹（上游 favoriteFolder / x/v3/fav/folder/fav）
    @discardableResult
    func favoriteFolder(mediaID: Int) async throws -> EmptyPayload {
        try await transport.postForm("/x/v3/fav/folder/fav", params: [
            ("media_id", "\(mediaID)"), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 取消收藏/订阅收藏夹（上游 unfavoriteFolder / x/v3/fav/folder/unfav）
    @discardableResult
    func unfavoriteFolder(mediaID: Int) async throws -> EmptyPayload {
        try await transport.postForm("/x/v3/fav/folder/unfav", params: [
            ("media_id", "\(mediaID)"), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 移动收藏资源到其他收藏夹（上游 moveFavResources / x/v3/fav/resource/move）
    @discardableResult
    func moveFavoriteResources(sourceMediaID: Int, targetMediaID: Int, mid: Int, resources: String) async throws -> EmptyPayload {
        try await transport.postForm("/x/v3/fav/resource/move", params: [
            ("src_media_id", "\(sourceMediaID)"), ("tar_media_id", "\(targetMediaID)"), ("mid", "\(mid)"),
            ("resources", resources), ("platform", "web"), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 复制收藏资源到其他收藏夹（上游 copyFavResources / x/v3/fav/resource/copy）
    @discardableResult
    func copyFavoriteResources(sourceMediaID: Int, targetMediaID: Int, mid: Int, resources: String) async throws -> EmptyPayload {
        try await transport.postForm("/x/v3/fav/resource/copy", params: [
            ("src_media_id", "\(sourceMediaID)"), ("tar_media_id", "\(targetMediaID)"), ("mid", "\(mid)"),
            ("resources", resources), ("platform", "web"), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }

    /// 清理失效收藏（上游 cleanInvalidFavResource / x/v3/fav/resource/clean）
    @discardableResult
    func cleanInvalidFavoriteResources(folderID: Int) async throws -> EmptyPayload {
        try await transport.postForm("/x/v3/fav/resource/clean", params: [
            ("media_id", "\(folderID)"), ("csrf", vault.cookies["bili_jct"] ?? "")
        ])
    }
}
