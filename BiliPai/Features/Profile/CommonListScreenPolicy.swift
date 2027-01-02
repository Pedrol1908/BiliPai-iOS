import Foundation

/// 上游 list/CommonListScreen.kt 的 Swift 对照：通用列表（收藏三内容模式、全播条目回退与过滤、详情渲染键→资源 aid 映射与批量移除/复制/移动的可操作 id 集合）。
enum FavoriteContentModeSpec: String, Equatable {
    case baseList
    case singleFolder
    case pager
}

enum FavoriteBrowseSectionSpec: String, Equatable {
    case owned
    case subscribed
}

struct FavoritePlayableItemSpec: Equatable {
    let bvid: String
    let isCollectionResource: Bool
}

struct FavoriteResourceItemSpec: Equatable {
    let aid: Int64
    let renderKey: String
}

func resolveFavoriteContentModeSpec(isFavoritePage: Bool, folderCount: Int) -> FavoriteContentModeSpec {
    if !isFavoritePage { return .baseList }
    if folderCount > 1 { return .pager }
    if folderCount == 1 { return .singleFolder }
    return .baseList
}

func resolveFavoritePlayAllItemsSpec(mode: FavoriteContentModeSpec, baseItems: [FavoritePlayableItemSpec], selectedFolderItems: [FavoritePlayableItemSpec], singleFolderItems: [FavoritePlayableItemSpec]) -> [FavoritePlayableItemSpec] {
    let candidateItems: [FavoritePlayableItemSpec]
    switch mode {
    case .pager: candidateItems = selectedFolderItems.isEmpty ? baseItems : selectedFolderItems
    case .singleFolder: candidateItems = singleFolderItems.isEmpty ? baseItems : singleFolderItems
    case .baseList: candidateItems = baseItems
    }
    return candidateItems.filter { !$0.isCollectionResource && !$0.bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
}

func resolveFavoriteDetailResourceIdsSpec(items: [FavoriteResourceItemSpec], keys: Set<String>, keyOf: (FavoriteResourceItemSpec) -> String) -> Set<Int64> {
    var out = Set<Int64>()
    for item in items where keys.contains(keyOf(item)) {
        if item.aid > 0 { out.insert(item.aid) }
    }
    return out
}