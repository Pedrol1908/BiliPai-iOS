import Foundation

/// 上游 message/InboxScreen.kt 的 Swift 对照：私信收件箱页（头像用 PageAwareAsyncImage 与 UserAvatarCornerMarkBadge 角标（resolveUserAvatarCornerMark）；会话行用 appCombinedClickable 与 asyncListItemMotion/rememberAsyncListMotionPhase；支持多选删除（DeleteSweep）与全部已读（DoneAll）、右上更多菜单（MoreVert）与设置（Settings）、联系人与添加人、通知与@与点赞入口；返回用 BackHandler；生命周期 RESUMED 重复触达刷新；已读状态与 MessageCenterPreferences 关联；会话项来自 SessionItem；列表用 AppLazyColumn 并带 RectangleShape 行；空/错误态与下拉刷新（AdaptivePullToRefreshBox）；系统窗口导航控制与导航动效组（NavigationControlMotionGroup）联动；浅色判定用 luminance 对比。
let INBOX_TOP_ICON_RESOURCES: [String] = ["chat", "mention", "notification", "thumbsUp"]

struct InboxUiStateSpec: Equatable {
    var sessionCount: Int = 0
    var unreadCount: Int = 0
    var isLoading: Bool = false
    var error: String? = nil
    var selecting: Bool = false
    var selectedCount: Int = 0
}

func shouldRefreshInboxOnResumeSpec(lifecycleState: String) -> Bool {
    lifecycleState == "RESUMED"
}

func shouldShowInboxSelectionModeSpec(selecting: Bool, selectedCount: Int) -> Bool {
    selecting && selectedCount > 0
}

func resolveInboxSelectionToggleSpec(selected: Set<String>, id: String) -> Set<String> {
    if selected.contains(id) { return selected.subtracting([id]) }
    return selected.union([id])
}

func shouldEnableInboxDeleteSpec(selectedCount: Int, isLoading: Bool) -> Bool {
    selectedCount > 0 && !isLoading
}

func shouldShowInboxEmptySpec(sessionCount: Int, isLoading: Bool, hasError: Bool) -> Bool {
    sessionCount == 0 && !isLoading && !hasError
}

func shouldShowInboxErrorSpec(hasError: Bool, sessionCount: Int) -> Bool {
    hasError && sessionCount == 0
}

func shouldShowInboxPullRefreshSpec(isLoading: Bool, sessionCount: Int) -> Bool {
    isLoading && sessionCount == 0
}

func resolveInboxUnreadBadgeTextSpec(unread: Int) -> String? {
    unread <= 0 ? nil : (unread > 99 ? "99+" : String(unread))
}

func shouldShowInboxAvatarCornerMarkSpec(mark: String?) -> Bool {
    guard let m = mark else { return false }
    return !m.isEmpty
}

func resolveInboxRowShapeSpec() -> String {
    "RectangleShape"
}

func shouldDismissInboxMenuOnActionSpec() -> Bool {
    true
}

func shouldClearInboxSelectionOnCancelSpec() -> Bool {
    true
}

func resolveInboxTopEntryKeysSpec() -> [String] {
    INBOX_TOP_ICON_RESOURCES
}

func shouldMarkAllInboxReadSpec(hasUnread: Bool) -> Bool {
    hasUnread
}

func shouldUseInboxCombinedClickSpec() -> Bool {
    true
}

func shouldTrackInboxScrollSpec() -> Bool {
    true
}

func resolveInboxSessionClickTargetSpec(talkerId: Int64, sessionType: Int, userName: String) -> String {
    "\(talkerId)|\(sessionType)|\(userName)"
}

func shouldPersistInboxReadStateSpec(preferencesUpdated: Bool) -> Bool {
    preferencesUpdated
}

func resolveInboxSelectionIdsSpec(selected: Set<String>) -> [String] {
    selected.sorted()
}

func shouldDismissInboxBackHandlerSpec(selecting: Bool) -> Bool {
    selecting
}

func shouldCloseInboxOnBackSpec(selecting: Bool) -> Bool {
    !selecting
}

func shouldRenderInboxSkeletonSpec(isLoading: Bool) -> Bool {
    isLoading
}

func resolveInboxMotionPhaseKeySpec(sessionId: String) -> String {
    sessionId
}

func shouldShowInboxMenuRefreshSpec(hasRefresh: Bool) -> Bool {
    hasRefresh
}

func shouldEnableInboxTopEntriesSpec(isLoggedIn: Bool) -> Bool {
    isLoggedIn
}

func resolveInboxTopBarTitleResourceSpec() -> String {
    "message_inbox_title"
}

func shouldUseInboxDarkStatBarSpec(isDark: Bool) -> Bool {
    isDark
}

func shouldRequestInboxListOnEnterSpec() -> Bool {
    true
}
func shouldResetInboxSelectionAfterDeleteSpec() -> Bool {
    true
}
func shouldUpdateInboxUnreadAfterReadSpec() -> Bool {
    true
}
func shouldShowInboxLoadingMoreSpec(isLoadingMore: Bool) -> Bool {
    isLoadingMore
}
func resolveInboxSessionKeySpec(talkerId: Int64, sessionType: Int) -> String {
    "\(talkerId):\(sessionType)"
}
func shouldUseInboxPullRefreshSpec() -> Bool {
    true
}
func shouldEmitInboxErrorPillSpec(hasMessage: Bool) -> Bool {
    hasMessage
}
func resolveInboxMoreMenuActionsSpec(hasSelection: Bool) -> [String] {
    hasSelection ? ["markRead", "delete"] : ["markRead", "settings"]
}
func shouldShowInboxSnackbarSpec(hasMessage: Bool) -> Bool {
    hasMessage
}
func resolveInboxAvatarUrlSpec(raw: String) -> String {
    raw
}
func shouldUseInboxAsyncMotionSpec() -> Bool {
    true
}
func shouldKeepInboxSessionListDuringRefreshSpec() -> Bool {
    true
}
func shouldIgnoreInboxTapDuringDeleteSpec(isDeleting: Bool) -> Bool {
    isDeleting
}
func resolveInboxSessionListContentPaddingSpec(bottom: Float) -> Float {
    max(bottom, 0)
}
func shouldShowInboxSelectionCountSpec(count: Int) -> Bool {
    count > 0
}