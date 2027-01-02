import Foundation

/// 上游 video/share/VideoShareSheet.kt 的 Swift 对照：视频分享弹层（分享面板支持 FlowRow 自适应图标网格、宽度上限 widthIn、底部导航栏内边距；分享渠道有 复制链接/下载/动态/链接/更多/外部打开/朋友/视频 图标与分享类型条（AppNativeSegmentedControl 或 BottomBarLiquidSegmentedControl 依据液态玻璃与 Miuix 非玻璃）；使用 ModalBottomSheet 与 rememberModalBottomSheetState，头部有封面 PageAwareAsyncImage、标题、播放量；含 AppCheckbox 勾选「同时评论」类选项与外部拖拽分享载荷（ExternalDragPayload / adaptiveExternalDragSource / LocalExternalDragShareEnabled）；多联系人选择可全选，确认后发送并通过 AppStatusPill / AppCircularProgressIndicator 反馈；失败含 ActivityNotFoundException 捕获；触感用 appActionWithFeedback 与 AppHapticScene；未登录时提示登录）。
let VIDEO_SHARE_MAX_SHEET_HEIGHT_FRACTION: Float = 0.85
let VIDEO_SHARE_MAX_VISIBLE_CONTACTS = 8

enum VideoShareTargetKindSpec: String {
    case copyLink = "copyLink"
    case download = "download"
    case dynamic = "dynamic"
    case openLink = "link"
    case more = "more"
    case externalOpen = "openInNew"
    case friends = "people"
    case video = "smartDisplay"
}

func resolveVideoShareTargetKeysSpec() -> [String] {
    ["copyLink", "download", "dynamic", "link", "more", "openInNew", "people", "smartDisplay"]
}

func shouldUseVideoShareLiquidSegmentedSpec(liquidGlassEnabled: Bool, miuixNonGlass: Bool) -> Bool {
    liquidGlassEnabled && !miuixNonGlass
}

func resolveVideoShareMaxHeightDpSpec(screenHeightDp: Float) -> Float {
    screenHeightDp * VIDEO_SHARE_MAX_SHEET_HEIGHT_FRACTION
}

func shouldEnableVideoShareContactSendSpec(selectedCount: Int, isSending: Bool) -> Bool {
    selectedCount > 0 && !isSending
}

func shouldShowVideoShareLoginHintSpec(isLoggedIn: Bool) -> Bool {
    !isLoggedIn
}

func shouldShareVideoLinkWithTitleSpec(title: String) -> Bool {
    !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveVideoShareLinkTextSpec(title: String, url: String) -> String {
    title.trimmingCharacters(in: .whitespaces).isEmpty ? url : title + " " + url
}

func shouldCatchShareActivityMissingSpec() -> Bool {
    true
}

func shouldAllowVideoShareExternalDragSpec(enabled: Bool, hasUri: Bool) -> Bool {
    enabled && hasUri
}

func shouldRequestVideoSharePermissionSpec(permission: String?, granted: Bool) -> Bool {
    permission == nil || !granted
}

func shouldShowVideoShareDownloadTargetSpec(hasDownloadUrl: Bool) -> Bool {
    hasDownloadUrl
}

func shouldShowVideoShareDynamicTargetSpec(hasDynamicTarget: Bool) -> Bool {
    hasDynamicTarget
}

func resolveVideoShareContactLimitSpec(available: Int) -> Int {
    min(max(available, 0), VIDEO_SHARE_MAX_VISIBLE_CONTACTS)
}

func shouldSelectAllVideoShareContactsSpec(allSelected: Bool, total: Int) -> [Int] {
    allSelected ? [] : Array(0..<max(total, 0))
}

func shouldMarkVideoShareMessageSentSpec(sent: Bool) -> Bool {
    sent
}

func resolveVideoSharePayloadSpec(bvid: String, cid: Int64) -> String {
    "\(bvid):\(cid)"
}

func shouldCopyVideoShareLinkSpec(kind: String) -> Bool {
    kind == "copyLink"
}

func shouldCloseVideoShareSheetOnSuccessSpec(sent: Bool) -> Bool {
    sent
}

func resolveVideoShareTitleFallbackSpec(title: String) -> String {
    title.trimmingCharacters(in: .whitespaces).isEmpty ? "视频" : title
}

func shouldShowVideoShareFollowerCountSpec(count: Int64) -> Bool {
    count >= 0
}

func shouldUseVideoShareActionFeedbackSpec() -> Bool {
    true
}

func resolveVideoShareSearchLimitSpec() -> Int {
    20
}

func shouldDisableVideoShareWhileSendingSpec(isSending: Bool) -> Bool {
    isSending
}

func shouldClearVideoShareSelectionSpec() -> Bool {
    true
}

func shouldShowVideoShareProgressSpec(isSending: Bool) -> Bool {
    isSending
}

func resolveVideoShareColumnCountSpec(widthDp: Float) -> Int {
    widthDp >= 400 ? 5 : 4
}

func shouldShowVideoShareCloseIconSpec() -> Bool {
    true
}
func shouldKeepVideoShareSheetOpenOnErrorSpec(errorOccurred: Bool) -> Bool {
    errorOccurred
}
func shouldOpenVideoShareSystemChooserSpec() -> Bool {
    true
}
func shouldTrackVideoShareChannelSpec() -> Bool {
    true
}
func resolveVideoShareSheetImmediateSpec() -> String {
    "rememberModalBottomSheetState"
}
func shouldUseVideoShareFillMaxHeightSpec() -> Bool {
    true
}
func shouldRefreshVideoShareContactsSpec() -> Bool {
    true
}
func shouldPreventVideoShareDuplicateSendSpec() -> Bool {
    true
}
func resolveVideoShareToastResourceSpec() -> String {
    "link_preview_copied_toast"
}
func shouldRequestVideoShareClipboardSpec() -> Bool {
    true
}
func shouldCloseVideoShareOnBackdropSpec() -> Bool {
    true
}
func shouldEnableVideoShareConfirmSpec() -> Bool {
    true
}
func shouldUseVideoShareFullWidthSpec() -> Bool {
    true
}
func shouldShowVideoShareTitleSpec(title: String) -> Bool {
    true
}
func shouldResetVideoShareContactFilterSpec() -> Bool {
    true
}
func resolveVideoShareMomentSourceSpec() -> String {
    "videoShare"
}