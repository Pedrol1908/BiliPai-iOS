import Foundation

/// 上游 dynamic/components/DynamicReactionSheet.kt 的 Swift 对照：动态点赞/转发用户弹层（按 mid+action 去重合并、hasMore=more 且 offset 非空且变化、-101/-352/-403 错误文案前缀、近末尾 4 项自动加载条件、560dp 限高/16 内边距/44dp 头像与 key mid_action_index）。
let DYNAMIC_REACTION_SHEET_MAX_HEIGHT_DP: Float = 560
let DYNAMIC_REACTION_SHEET_CONTENT_PADDING_DP: Float = 16
let DYNAMIC_REACTION_TITLE_PADDING_DP: Float = 16
let DYNAMIC_REACTION_ITEM_VERTICAL_PADDING_DP: Float = 12
let DYNAMIC_REACTION_ROW_SPACING_DP: Float = 12
let DYNAMIC_REACTION_AVATAR_SIZE_DP: Float = 44
let DYNAMIC_REACTION_LOADING_ICON_SIZE_DP: Float = 24
let DYNAMIC_REACTION_PREFETCH_TAIL_COUNT = 4
let DYNAMIC_REACTION_DEFAULT_TITLE = "点赞和转发"

struct DynamicReactionUserSpec: Equatable {
    let mid: Int64
    let action: String
    let name: String
    let face: String
}

struct DynamicReactionErrorSpec: Equatable {
    let message: String
    let resource: String?
}

func mergeDynamicReactionUsersSpec(existing: [DynamicReactionUserSpec], incoming: [DynamicReactionUserSpec]) -> [DynamicReactionUserSpec] {
    var seen = Set<String>()
    var out: [DynamicReactionUserSpec] = []
    for user in existing + incoming {
        let key = "\(user.mid)|\(user.action)"
        if seen.insert(key).inserted { out.append(user) }
    }
    return out
}

func resolveDynamicReactionHasMoreSpec(pageHasMore: Bool, pageOffset: String, currentOffset: String) -> Bool {
    let trimmed = pageOffset.trimmingCharacters(in: .whitespacesAndNewlines)
    return pageHasMore && !trimmed.isEmpty && pageOffset != currentOffset
}

func resolveDynamicReactionErrorSpec(rawMessage: String?) -> DynamicReactionErrorSpec {
    let message = (rawMessage ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "加载失败" : rawMessage!
    if message.contains("-101") { return DynamicReactionErrorSpec(message: message, resource: "w11_reaction_err_101_fmt") }
    if message.contains("-352") { return DynamicReactionErrorSpec(message: message, resource: "w11_reaction_err_352_fmt") }
    if message.contains("-403") { return DynamicReactionErrorSpec(message: message, resource: "w11_reaction_err_403_fmt") }
    return DynamicReactionErrorSpec(message: message, resource: nil)
}

func shouldAutoLoadMoreDynamicReactionsSpec(loaded: Bool, hasMore: Bool, loading: Bool, hasError: Bool, totalItemsCount: Int, lastVisibleIndex: Int) -> Bool {
    if !loaded || !hasMore || loading || hasError || totalItemsCount <= 0 { return false }
    let threshold = max(totalItemsCount - DYNAMIC_REACTION_PREFETCH_TAIL_COUNT, 0)
    return lastVisibleIndex >= threshold
}

func resolveDynamicReactionItemKeySpec(mid: Int64, action: String, index: Int) -> String {
    "\(mid)_\(action)_\(index)"
}