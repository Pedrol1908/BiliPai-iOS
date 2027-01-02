import Foundation

/// 上游 list/FavoriteCollectionPolicy.kt 的 Swift 对照：收藏夹路由/媒体 ID/预览封面/标签、订阅夹合并去重、查询过滤与重试请求。
struct FavoriteCollectionRoute: Equatable {
    let type: String
    let id: Int64
    let mid: Int64
    let title: String
    var ownerName: String = ""
    var sharedElementTransition: Bool = false
}

func resolveFavoriteCollectionSharedElementId(type: String, id: Int64) -> String? {
    let normalizedType = type.trimmingCharacters(in: .whitespacesAndNewlines)
    if normalizedType.isEmpty || id <= 0 { return nil }
    return "\(normalizedType):\(id)"
}

/// 文档 x/v3/fav/resource/list：ps 定义域 1-20。
let FAVORITE_RESOURCE_PAGE_SIZE_MAX = 20

func resolveFavoriteFolderContentPageSize() -> Int { FAVORITE_RESOURCE_PAGE_SIZE_MAX }

func normalizeFavoriteResourcePageSize(_ ps: Int) -> Int {
    min(max(ps, 1), FAVORITE_RESOURCE_PAGE_SIZE_MAX)
}

enum FavoriteCollectionFolderSource: String, Equatable {
    case owned, subscribed
}

struct FavoriteFolderInput: Equatable {
    var id: Int64 = 0
    var fid: Int64 = 0
    var mid: Int64 = 0
    var type: Int = 0
    var title: String = ""
    var cover: String = ""
    var source: FavoriteCollectionFolderSource = .owned
    var ownerName: String = ""
    var upperName: String = ""
}

struct FavoriteVideoItemInput: Equatable {
    let bvid: String
    var title: String = ""
    var pic: String = ""
    var isCollectionResource: Bool = false
    var collectionId: Int64 = 0
    var collectionMid: Int64 = 0
    var ownerName: String = ""

    init(bvid: String, title: String = "", pic: String = "", isCollectionResource: Bool = false, collectionId: Int64 = 0, collectionMid: Int64 = 0, ownerName: String = "") {
        self.bvid = bvid
        self.title = title
        self.pic = pic
        self.isCollectionResource = isCollectionResource
        self.collectionId = collectionId
        self.collectionMid = collectionMid
        self.ownerName = ownerName
    }
}

func resolveSubscribedFavoritePreviewCover(_ folder: FavoriteFolderInput) -> String? {
    if folder.source != .subscribed { return nil }
    let trimmed = folder.cover.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? nil : trimmed
}

/// collected/list 的 id/fid 只在各自 type 内唯一。
func resolveSubscribedFavoriteFolderKey(_ folder: FavoriteFolderInput) -> String {
    "\(folder.type):\(folder.id)_\(folder.fid)"
}

func resolveFavoriteFolderPreviewCover(folder: FavoriteFolderInput, loadedItems: [FavoriteVideoItemInput]) -> String? {
    let cover = folder.cover.trimmingCharacters(in: .whitespacesAndNewlines)
    if !cover.isEmpty { return cover }
    for item in loadedItems {
        let pic = item.pic.trimmingCharacters(in: .whitespacesAndNewlines)
        if !pic.isEmpty { return pic }
    }
    return nil
}

func mergeFavoriteFoldersForDisplay(ownedFolders: [FavoriteFolderInput], subscribedFolders: [FavoriteFolderInput]) -> [FavoriteFolderInput] {
    var seenIds = Set<Int64>()
    return (ownedFolders + subscribedFolders).filter { folder in
        let valid = folder.id > 0 && !folder.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return valid && seenIds.insert(folder.id).inserted
    }
}

func resolveFavoriteFolderTabLabel(_ folder: FavoriteFolderInput) -> String {
    folder.source == .subscribed ? "\(folder.title) · 订阅" : folder.title
}

func resolveFavoriteCollectionMediaId(_ folder: FavoriteFolderInput) -> Int64 {
    if folder.source != .subscribed {
        return folder.id > 0 ? folder.id : folder.fid
    }
    var normalizedFromFid: Int64? = nil
    if folder.fid > 0 && folder.mid > 0 {
        let suffix = String(format: "%02lld", folder.mid % 100)
        normalizedFromFid = Int64("\(folder.fid)\(suffix)")
    }
    if folder.id > 0 && folder.id == normalizedFromFid { return folder.id }
    if folder.id > 0 && folder.id != folder.fid && folder.id > 100_000_000 { return folder.id }
    if let normalized = normalizedFromFid { return normalized }
    if folder.id > 0 { return folder.id }
    return folder.fid
}

func resolveSubscribedFavoriteCollectionRoute(_ folder: FavoriteFolderInput) -> FavoriteCollectionRoute? {
    if folder.source != .subscribed || folder.type != 21 { return nil }
    if folder.id <= 0 || folder.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
    return FavoriteCollectionRoute(type: "favorite_season", id: folder.id, mid: folder.mid, title: folder.title, ownerName: folder.upperName, sharedElementTransition: true)
}

/// 非 type=21 的订阅夹也走合集详情页时，允许列表→详情做共享元素。
func resolveSubscribedFavoriteFolderRoute(_ folder: FavoriteFolderInput) -> FavoriteCollectionRoute? {
    if let collectionRoute = resolveSubscribedFavoriteCollectionRoute(folder) { return collectionRoute }
    if folder.source != .subscribed { return nil }
    let mediaId = resolveFavoriteCollectionMediaId(folder)
    if mediaId <= 0 || folder.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return nil }
    return FavoriteCollectionRoute(type: "favorite", id: mediaId, mid: folder.mid, title: folder.title, ownerName: folder.upperName, sharedElementTransition: true)
}

func filterFavoriteFoldersByQuery(folders: [FavoriteFolderInput], query: String) -> [FavoriteFolderInput] {
    let normalizedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
    if normalizedQuery.isEmpty { return folders }
    return folders.filter { $0.title.range(of: normalizedQuery, options: .caseInsensitive) != nil }
}

func resolveFavoriteCollectionRoute(_ item: FavoriteVideoItemInput) -> FavoriteCollectionRoute? {
    if !item.isCollectionResource || item.collectionId <= 0 { return nil }
    return FavoriteCollectionRoute(type: "favorite_season", id: item.collectionId, mid: item.collectionMid, title: item.title, ownerName: item.ownerName)
}

enum FavoriteCollectionError: Error, Equatable {
    case incompleteResponse, notExecuted, cancelled
}

func resolveFavoriteFolderItems(expectedItemCount: Int, resources: [FavoriteVideoItemInput]?) -> Result<[FavoriteVideoItemInput], FavoriteCollectionError> {
    if resources == nil && expectedItemCount > 0 { return .failure(.incompleteResponse) }
    return .success(resources ?? [])
}

/// 收藏夹请求最多尝试 maxAttempts 次（默认 2 次、间隔 400ms）；取消异常直接透传不重试。
func requestFavoriteFolderWithRetry<T>(maxAttempts: Int = 2, retryDelayNanos: UInt64 = 400_000_000, request: () async -> Result<T, FavoriteCollectionError>) async -> Result<T, FavoriteCollectionError> {
    precondition(maxAttempts > 0)
    var lastFailure: FavoriteCollectionError = .notExecuted
    for attempt in 0..<maxAttempts {
        let result = await request()
        switch result {
        case .success(let value): return .success(value)
        case .failure(let error):
            if error == .cancelled { return .failure(error) }
            lastFailure = error
            if attempt < maxAttempts - 1 { try? await Task.sleep(nanoseconds: retryDelayNanos) }
        }
    }
    return .failure(lastFailure)
}