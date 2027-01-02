import Foundation

/// 上游 video/ui/components/RelatedVideoActionSheet.kt 的 Swift 对照：相关推荐操作弹层（bvid 非空才接入 BPX 扩展菜单且菜单展示中时不渲染本弹层；模型按 bvid+UP mid+UP 名+上下文记忆；玻璃模式高度上限 0.85 屏高并可滚动、非玻璃加导航栏内边距；操作顺序：稍后看 →（bvid 非空时）下一首播放/加入队列 → 自定义扩展 → 反馈原因网格；分隔线 alpha 0.45；入队成功/重复文案键成对；玻璃宿主通过 dismiss 动作延迟分发）。
let RELATED_ACTION_GLASS_MAX_HEIGHT_FRACTION: Float = 0.85
let RELATED_ACTION_BOTTOM_PADDING_DP: Float = 8
let RELATED_ACTION_DIVIDER_ALPHA: Float = 0.45
let RELATED_ACTION_WATCH_LATER_RESOURCE = "w10v_add_watch_later"
let RELATED_ACTION_PLAY_NEXT_RESOURCE = "w10v_play_next_in_queue"
let RELATED_ACTION_PLAY_NEXT_DONE_RESOURCE = "w10v_set_play_next_done"
let RELATED_ACTION_PLAY_NEXT_DUP_RESOURCE = "w10v_already_playing_this"
let RELATED_ACTION_ADD_QUEUE_RESOURCE = "w10v_add_to_queue"
let RELATED_ACTION_ADDED_QUEUE_RESOURCE = "w10v_added_to_queue"
let RELATED_ACTION_ALREADY_QUEUE_RESOURCE = "w10v_already_in_queue"
let RELATED_ACTION_BPX_ACTIONS_RESOURCE = "bpx_actions"
let RELATED_ACTION_FEEDBACK_RESOURCE = "w10v_feedback"
let RELATED_ACTION_FEEDBACK_SUB_RESOURCE = "w10v_feedback_sub"

struct RelatedPlaylistItemSpec: Equatable {
    let bvid: String
    let cid: Int64
    let title: String
    let cover: String
    let owner: String
    let ownerFace: String
    let duration: Int64
}

func shouldHandleRelatedBpxExtrasSpec(bvid: String) -> Bool {
    !bvid.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func shouldRenderRelatedActionSheetSpec(extensionsShowing: Bool) -> Bool {
    !extensionsShowing
}

func resolveRelatedActionGlassMaxHeightDpSpec(screenHeightDp: Float) -> Float {
    screenHeightDp * RELATED_ACTION_GLASS_MAX_HEIGHT_FRACTION
}

func shouldShowRelatedPlaylistActionsSpec(bvid: String) -> Bool {
    shouldHandleRelatedBpxExtrasSpec(bvid: bvid)
}

func resolveRelatedActionDismissModeSpec(glass: Bool, hasDismissDispatcher: Bool) -> String {
    (glass && hasDismissDispatcher) ? "deferred" : "immediate"
}

func resolveRelatedPlayNextToastResourceSpec(added: Bool) -> String {
    added ? RELATED_ACTION_PLAY_NEXT_DONE_RESOURCE : RELATED_ACTION_PLAY_NEXT_DUP_RESOURCE
}

func resolveRelatedAddQueueToastResourceSpec(added: Bool) -> String {
    added ? RELATED_ACTION_ADDED_QUEUE_RESOURCE : RELATED_ACTION_ALREADY_QUEUE_RESOURCE
}

func resolveRelatedPlaylistItemSpec(bvid: String, cid: Int64, title: String, pic: String, ownerName: String, ownerFace: String, duration: Int) -> RelatedPlaylistItemSpec {
    RelatedPlaylistItemSpec(bvid: bvid, cid: cid, title: title, cover: pic, owner: ownerName, ownerFace: ownerFace, duration: Int64(duration))
}

func resolveRelatedActionModelCacheKeySpec(bvid: String, ownerMid: Int64, ownerName: String) -> String {
    "\(bvid)|\(ownerMid)|\(ownerName)"
}

func resolveRelatedActionSectionOrderSpec(hasBvid: Bool, hasExtensions: Bool) -> [String] {
    var rows = ["watchLater"]
    if hasBvid { rows += ["playNext", "addToQueue"] }
    if hasExtensions { rows += ["bpxActions"] }
    rows += ["feedback"]
    return rows
}