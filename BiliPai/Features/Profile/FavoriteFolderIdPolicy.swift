import Foundation

/// 上游 FavoriteFolderIdPolicy.kt 的 Swift 对照：收藏夹 media_id 优先 id 再回退 fid。
enum FavoriteFolderIdPolicy {
    static func resolveFavoriteFolderMediaId(id: Int64, fid: Int64) -> Int64 {
        if id > 0 { return id }
        if fid > 0 { return fid }
        return 0
    }
}