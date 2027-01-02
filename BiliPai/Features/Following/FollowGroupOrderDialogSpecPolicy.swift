import Foundation

/// 上游 following/FollowGroupOrderDialog.kt 的 Swift 对照：关注分组排序弹窗（ViewModel 键 follow_group_order_{ownerMid}；身份不匹配/ownerMid<=0/状态身份不一致即关闭，否则触发加载；保存完成且身份一致时消费标记、回调 (identity, draft) 并关闭；内容仅身份一致时渲染；忙碌 = 加载中或保存中；返回请求在保存中忽略、有改动先弹放弃确认；列表高度 = clamp(容器高 - 260dp, 64dp, 420dp)；行支持上移/下移按钮门控与长按拖动（拖动项 zIndex 1、位移按目标行中心计算、阴影 4dp）；空态区分无自定义分组与加载/错误提示文案）。
let FOLLOW_GROUP_ORDER_VM_KEY_PREFIX = "follow_group_order_"
let FOLLOW_GROUP_LIST_HEIGHT_SUBTRACT_DP: Float = 260
let FOLLOW_GROUP_LIST_MIN_HEIGHT_DP: Float = 64
let FOLLOW_GROUP_LIST_MAX_HEIGHT_DP: Float = 420
let FOLLOW_GROUP_DRAG_SHADOW_ELEVATION_DP: Float = 4
let FOLLOW_GROUP_DRAG_HANDLE_SIZE_DP: Float = 48
let FOLLOW_GROUP_TITLE_RESOURCE = "w14_follow_group_order_title"
let FOLLOW_GROUP_HINT_RESOURCE = "w14_follow_group_order_hint"
let FOLLOW_GROUP_LOADING_RESOURCE = "w14_loading_groups"
let FOLLOW_GROUP_EMPTY_RESOURCE = "w14_no_custom_groups"
let FOLLOW_GROUP_COUNT_FMT_RESOURCE = "w14_people_count_fmt"
let FOLLOW_GROUP_MOVE_UP_FMT_RESOURCE = "w14_spc_move_up_fmt"
let FOLLOW_GROUP_MOVE_DOWN_FMT_RESOURCE = "w14_spc_move_down_fmt"
let FOLLOW_GROUP_DRAG_FMT_RESOURCE = "w14_spc_drag_fmt"

func resolveFollowGroupOrderViewModelKeySpec(ownerMid: Int64) -> String {
    "\(FOLLOW_GROUP_ORDER_VM_KEY_PREFIX)\(ownerMid)"
}

func shouldDismissFollowGroupOrderDialogSpec(identityMid: Int64?, ownerMid: Int64, stateIdentityKey: String?, currentIdentityKey: String) -> Bool {
    identityMid != ownerMid || ownerMid <= 0 || stateIdentityKey != currentIdentityKey
}

func shouldFireFollowGroupSavedSpec(saved: Bool, stateIdentityKey: String?, currentIdentityKey: String) -> Bool {
    saved && stateIdentityKey == currentIdentityKey
}

func shouldRenderFollowGroupOrderContentSpec(identityMid: Int64?, ownerMid: Int64, stateIdentityMatches: Bool) -> Bool {
    identityMid == ownerMid && stateIdentityMatches
}

func isFollowGroupOrderBusySpec(loading: Bool, saving: Bool) -> Bool {
    loading || saving
}

func resolveFollowGroupRequestDismissSpec(saving: Bool, dirty: Bool) -> String {
    if saving { return "ignore" }
    return dirty ? "confirmDiscard" : "dismiss"
}

func resolveFollowGroupListMaxHeightDpSpec(containerHeightDp: Float) -> Float {
    min(max(containerHeightDp - FOLLOW_GROUP_LIST_HEIGHT_SUBTRACT_DP, FOLLOW_GROUP_LIST_MIN_HEIGHT_DP), FOLLOW_GROUP_LIST_MAX_HEIGHT_DP)
}

func isFollowGroupMoveUpEnabledSpec(index: Int, busy: Bool, dragging: Bool) -> Bool {
    !busy && !dragging && index > 0
}

func isFollowGroupMoveDownEnabledSpec(index: Int, lastIndex: Int, busy: Bool, dragging: Bool) -> Bool {
    !busy && !dragging && index < lastIndex
}

func shouldShowFollowGroupEmptyStateSpec(originalLoaded: Bool, draftEmpty: Bool) -> Bool {
    originalLoaded && draftEmpty
}

func resolveFollowGroupDragTranslationYPxSpec(dragCenterY: Float, itemOffset: Int, itemSize: Int) -> Float {
    dragCenterY - Float(itemOffset) - Float(itemSize) / 2
}

func isFollowGroupScrollEnabledSpec(busy: Bool, dragging: Bool) -> Bool {
    !busy && !dragging
}

func resolveFollowGroupMoveNeighborIndexSpec(index: Int, lastIndex: Int, direction: String) -> Int? {
    let target = direction == "up" ? index - 1 : index + 1
    return (target >= 0 && target <= lastIndex) ? target : nil
}