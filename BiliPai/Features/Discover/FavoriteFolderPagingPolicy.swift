import Foundation

/// 上游 list/FavoritePagingSources.kt 的 Swift 对照：订阅收藏夹分页去重与按总数/页大小判定下一页。
struct FavoriteFolderPageItem: Equatable {
    let key: String
    let title: String

    init(key: String, title: String = "") {
        self.key = key
        self.title = title
    }
}

struct FavoriteFolderPageData: Equatable {
    let folders: [FavoriteFolderPageItem]
    let totalCount: Int
}

struct SubscribedFolderPageChunk: Equatable {
    let number: Int
    let folders: [FavoriteFolderPageItem]
    let totalCount: Int
}

struct FavoriteFolderPageOutput: Equatable {
    let chunk: SubscribedFolderPageChunk
    let nextNumber: Int?
}

struct SubscribedFolderPagingState {
    private var seen: Set<String> = []

    mutating func resolvePage(number: Int, page: FavoriteFolderPageData, pageSize: Int, key: (FavoriteFolderPageItem) -> String = { $0.key }) -> FavoriteFolderPageOutput {
        let fresh = page.folders.filter { seen.insert(key($0)).inserted }
        let more: Bool
        if page.totalCount > 0 {
            more = !fresh.isEmpty && seen.count < page.totalCount
        } else {
            more = !fresh.isEmpty && page.folders.count >= max(pageSize, 1)
        }
        let chunk = SubscribedFolderPageChunk(number: number, folders: fresh, totalCount: page.totalCount)
        return FavoriteFolderPageOutput(chunk: chunk, nextNumber: more ? number + 1 : nil)
    }
}