import Foundation

/// 上游 space/FavoriteResourceOrderViewModel.kt 的 Swift 对照：收藏资源排序（草稿 dirty orderKey 比较、加载/翻页/移动/保存门控、归属与内容变化四类校验文案、读取失败回退「读取失败，请重试」）。
struct FavoriteMediaRefSpec: Equatable {
    let orderKey: String
    let id: Int64
    let type: Int
}

struct FavoriteResourceOrderStateSpec: Equatable {
    var identityMid: Int64 = 0
    var folderId: Int64 = 0
    var ownerMid: Int64 = 0
    var original: [FavoriteMediaRefSpec]? = nil
    var draft: [FavoriteMediaRefSpec] = []
    var page: Int = 0
    var hasMore: Bool = false
    var total: Int? = nil
    var loading: Bool = false
    var saving: Bool = false
    var error: String? = nil
    var saved: Bool = false
    var dirty: Bool {
        guard let original = original else { return false }
        return original.map { $0.orderKey } != draft.map { $0.orderKey }
    }
}

let FAVORITE_ORDER_OWNER_MISSING_MESSAGE = "无法确认收藏夹归属，请重新读取"
let FAVORITE_ORDER_ONLY_OWN_MESSAGE = "只能排序自己的收藏夹"
let FAVORITE_ORDER_ITEMS_CHANGED_MESSAGE = "收藏夹内容已变化，请重新读取"
let FAVORITE_ORDER_EMPTY_PAGE_MESSAGE = "分页内容为空，请重试"
let FAVORITE_ORDER_INVALID_ITEM_MESSAGE = "收藏内容身份无效，请重新读取"
let FAVORITE_ORDER_READ_FAILED_MESSAGE = "读取失败，请重试"

func shouldBeginFavoriteResourceOrderLoadSpec(isCurrentIdentity: Bool, saving: Bool, identityMid: Int64, ownerMid: Int64) -> Bool {
    isCurrentIdentity && !saving && identityMid == ownerMid
}

func shouldLoadNextFavoriteResourcePageSpec(isCurrentIdentity: Bool, loading: Bool, saving: Bool, folderId: Int64, identityMid: Int64, ownerMid: Int64, page: Int, hasMore: Bool) -> Bool {
    if !isCurrentIdentity || loading || saving || folderId <= 0 || identityMid != ownerMid { return false }
    if page > 0 && !hasMore { return false }
    return true
}

func validateFavoriteResourceOrderPageSpec(hasInfo: Bool, owner: Int64, ownerMid: Int64, currentTotal: Int?, mediaCount: Int, incoming: [FavoriteMediaRefSpec]) -> String? {
    if !hasInfo { return FAVORITE_ORDER_OWNER_MISSING_MESSAGE }
    if owner != ownerMid { return FAVORITE_ORDER_ONLY_OWN_MESSAGE }
    if let total = currentTotal, total != mediaCount { return FAVORITE_ORDER_ITEMS_CHANGED_MESSAGE }
    if incoming.isEmpty && mediaCount != 0 { return FAVORITE_ORDER_EMPTY_PAGE_MESSAGE }
    let keys = incoming.map { $0.orderKey }
    if Set(keys).count != keys.count { return FAVORITE_ORDER_ITEMS_CHANGED_MESSAGE }
    if !incoming.allSatisfy({ $0.id > 0 && $0.type > 0 }) { return FAVORITE_ORDER_INVALID_ITEM_MESSAGE }
    return nil
}

func shouldApplyFavoriteResourceOrderMoveSpec(isCurrentIdentity: Bool, loading: Bool, saving: Bool) -> Bool {
    isCurrentIdentity && !loading && !saving
}

func shouldSaveFavoriteResourceOrderSpec(isCurrentIdentity: Bool, loading: Bool, saving: Bool, dirty: Bool) -> Bool {
    isCurrentIdentity && !loading && !saving && dirty
}

func resolveFavoriteResourceOrderReadFailureSpec(_ state: FavoriteResourceOrderStateSpec, errorMessage: String?) -> FavoriteResourceOrderStateSpec {
    var next = state
    next.loading = false
    let trimmed = (errorMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    next.error = trimmed.isEmpty ? FAVORITE_ORDER_READ_FAILED_MESSAGE : errorMessage
    return next
}