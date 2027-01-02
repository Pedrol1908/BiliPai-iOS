import Foundation

/// 上游 space/FavoriteResourceOrderDialog.kt 的 Swift 对照：收藏夹内容排序弹窗（ViewModel 键 favorite_resource_order_{folderId}；身份不匹配或 ownerMid<=0 即关闭，否则载入 folderId+ownerMid；保存完成且身份一致时消费标记、回调并关闭；内容仅身份一致渲染；忙碌=加载或保存；保存中忽略返回、有改动先确认放弃；列表最大高 clamp(容器高-360dp,64dp,420dp)；条目键 orderKey，行纵向 4dp，拖动项 zIndex 1、位移按目标行中心、阴影 4dp；上移/下移按钮与无障碍动作按首尾禁用；空态区分「原列表已载入但为空」；标题/提示/加载/空态/拖动/上下移资源键）。
let FAV_ORDER_VM_KEY_PREFIX = "favorite_resource_order_"
let FAV_ORDER_LIST_HEIGHT_SUBTRACT_DP: Float = 360
let FAV_ORDER_LIST_MIN_HEIGHT_DP: Float = 64
let FAV_ORDER_LIST_MAX_HEIGHT_DP: Float = 420
let FAV_ORDER_ROW_VERTICAL_PADDING_DP: Float = 4
let FAV_ORDER_DRAG_SHADOW_DP: Float = 4
let FAV_ORDER_DRAG_HANDLE_SIZE_DP: Float = 48
let FAV_ORDER_TITLE_RESOURCE = "w14_spc_order_dialog_title"
let FAV_ORDER_HINT_RESOURCE = "w14_spc_order_dialog_hint"
let FAV_ORDER_LOADING_RESOURCE = "w14_spc_loading_fav_items"
let FAV_ORDER_EMPTY_RESOURCE = "w14_spc_empty_folder"
let FAV_ORDER_MOVE_UP_FMT_RESOURCE = "w14_spc_move_up_fmt"
let FAV_ORDER_MOVE_DOWN_FMT_RESOURCE = "w14_spc_move_down_fmt"
let FAV_ORDER_DRAG_FMT_RESOURCE = "w14_spc_drag_fmt"
let FAV_ORDER_A11Y_MOVE_UP_TEXT = "上移"
let FAV_ORDER_A11Y_MOVE_DOWN_TEXT = "下移"

func resolveFavoriteOrderViewModelKeySpec(folderId: Int64) -> String {
    "\(FAV_ORDER_VM_KEY_PREFIX)\(folderId)"
}

func shouldDismissFavoriteOrderDialogSpec(identityMid: Int64?, ownerMid: Int64, stateIdentityKey: String?, currentIdentityKey: String) -> Bool {
    identityMid != ownerMid || ownerMid <= 0 || stateIdentityKey != currentIdentityKey
}

func shouldFireFavoriteOrderSavedSpec(saved: Bool, stateIdentityKey: String?, currentIdentityKey: String) -> Bool {
    saved && stateIdentityKey == currentIdentityKey
}

func shouldRenderFavoriteOrderContentSpec(identityMid: Int64?, ownerMid: Int64, stateIdentityMatches: Bool) -> Bool {
    identityMid == ownerMid && stateIdentityMatches
}

func resolveFavoriteOrderListMaxHeightDpSpec(containerHeightDp: Float) -> Float {
    min(max(containerHeightDp - FAV_ORDER_LIST_HEIGHT_SUBTRACT_DP, FAV_ORDER_LIST_MIN_HEIGHT_DP), FAV_ORDER_LIST_MAX_HEIGHT_DP)
}

func resolveFavoriteOrderDismissModeSpec(saving: Bool, dirty: Bool) -> String {
    if saving { return "ignore" }
    return dirty ? "confirmDiscard" : "dismiss"
}

func isFavoriteOrderMoveUpEnabledSpec(index: Int, busy: Bool, dragging: Bool) -> Bool {
    !busy && !dragging && index > 0
}

func isFavoriteOrderMoveDownEnabledSpec(index: Int, lastIndex: Int, busy: Bool, dragging: Bool) -> Bool {
    !busy && !dragging && index < lastIndex
}

func shouldShowFavoriteOrderEmptyStateSpec(originalLoaded: Bool, draftEmpty: Bool) -> Bool {
    originalLoaded && draftEmpty
}

func resolveFavoriteOrderDragTranslationYPxSpec(dragCenterY: Float, itemOffset: Int, itemSize: Int) -> Float {
    dragCenterY - Float(itemOffset) - Float(itemSize) / 2
}

func resolveFavoriteOrderCustomActionsSpec(busy: Bool, index: Int, lastIndex: Int) -> [String] {
    if busy { return [] }
    var actions: [String] = []
    if index > 0 { actions.append(FAV_ORDER_A11Y_MOVE_UP_TEXT) }
    if index < lastIndex { actions.append(FAV_ORDER_A11Y_MOVE_DOWN_TEXT) }
    return actions
}

func isFavoriteOrderScrollEnabledSpec(busy: Bool, dragging: Bool) -> Bool {
    !busy && !dragging
}