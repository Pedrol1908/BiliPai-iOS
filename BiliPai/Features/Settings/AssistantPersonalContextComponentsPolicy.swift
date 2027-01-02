import Foundation

/// 上游 settings/AssistantPersonalContextComponents.kt 的 Swift 对照：AI 助手个人上下文设置组件（来源图标映射 personalContextSourceIcon：动态摘要 DYNAMIC_DIGEST、观看历史 WATCH_HISTORY、收藏夹 FAVORITE_FOLDERS、关注 FOLLOWINGS 各取 Ph/ms 两套图标资源；设置项使用 AppContentCard、AppFilterChip 选中态、AppCheckbox 多选、AppOutlinedTextField 输入、AppOutlinedButton/AppButton/AppTextButton 动作；弹层组件含 AppModalBottomSheet、AppAlertDialog 与 AppDialogAction（含 Tone 危险色），对话框布局按 resolveAppContentDialogLayoutPolicy；多选列表用 AppLazyColumn；可访问性语义 LiveRegionMode 用于内容更新提示；支持 FlowRow 换行排布与 horizontalScroll/verticalScroll；图标形状 CircleShape 与 RoundedCornerShape；隐私说明与数据来源免责声明文本；勾选策略与保存回调）。
let ASSISTANT_CONTEXT_CARD_PADDING_DP: Float = 16
let ASSISTANT_CONTEXT_ICON_SIZE_DP: Float = 24
let ASSISTANT_CONTEXT_LIST_ITEM_MIN_HEIGHT_DP: Float = 48

struct AssistantContextSelectionSpec: Equatable {
    var dynamicDigest: Bool = false
    var watchHistory: Bool = false
    var favoriteFolders: Bool = false
    var followings: Bool = false
}

func resolvePersonalContextSourceIconKeysSpec() -> [String] {
    [
        "DYNAMIC_DIGEST:ph_book_open_24/ms_list_alt_24",
        "WATCH_HISTORY:ph_clock_counter_clockwise_24/ms_history_24",
        "FAVORITE_FOLDERS:ph_bookmarks_24/ms_collections_bookmark_24",
        "FOLLOWINGS:ph_users_24/ms_groups_24"
    ]
}

func resolvePersonalContextSourceKeysSpec() -> [String] {
    ["DYNAMIC_DIGEST", "WATCH_HISTORY", "FAVORITE_FOLDERS", "FOLLOWINGS"]
}

func shouldShowPersonalContextResumePromptSpec(hasSavedSelection: Bool) -> Bool {
    hasSavedSelection
}

func shouldEnablePersonalContextConfirmSpec(anySelected: Bool, isBusy: Bool) -> Bool {
    anySelected && !isBusy
}

func shouldClosePersonalContextDialogOnConfirmSpec(confirmed: Bool) -> Bool {
    confirmed
}

func shouldShowPersonalContextLiveRegionSpec(textChanged: Bool) -> Bool {
    textChanged
}

func resolvePersonalContextCardPaddingDpSpec() -> Float {
    ASSISTANT_CONTEXT_CARD_PADDING_DP
}

func resolvePersonalContextIconSizeDpSpec() -> Float {
    ASSISTANT_CONTEXT_ICON_SIZE_DP
}

func shouldClearPersonalContextSelectionSpec(clearTapped: Bool) -> Bool {
    clearTapped
}

func shouldUsePersonalContextFlowRowSpec(itemCount: Int) -> Bool {
    itemCount > 2
}

func shouldShowPersonalContextAllSelectedSpec(selectedCount: Int, total: Int) -> Bool {
    total > 0 && selectedCount == total
}

func resolvePersonalContextToggleAllSpec(selected: AssistantContextSelectionSpec, selectAll: Bool) -> AssistantContextSelectionSpec {
    if selectAll { return AssistantContextSelectionSpec(dynamicDigest: true, watchHistory: true, favoriteFolders: true, followings: true) }
    return AssistantContextSelectionSpec()
}

func shouldShowPersonalContextPrivacyNoteSpec() -> Bool {
    true
}

func shouldDismissPersonalContextSheetOnBackdropSpec(isBusy: Bool) -> Bool {
    !isBusy
}

func shouldShowPersonalContextLoadingSpec(isLoading: Bool) -> Bool {
    isLoading
}

func shouldDisablePersonalContextTogglesWhileLoadingSpec(isLoading: Bool) -> Bool {
    isLoading
}

func resolvePersonalContextDangerActionToneSpec(destructive: Bool) -> String {
    destructive ? "danger" : "normal"
}

func shouldShowPersonalContextEmptySpec(itemCount: Int) -> Bool {
    itemCount == 0
}

func shouldUsePersonalContextRoundedShapeSpec() -> Bool {
    true
}

func shouldAnimatePersonalContextRevealSpec(reduceMotion: Bool) -> Bool {
    !reduceMotion
}

func shouldCapPersonalContextSelectionCountSpec(count: Int, limit: Int) -> Bool {
    count >= limit
}

func resolvePersonalContextSelectionCountSpec(_ selection: AssistantContextSelectionSpec) -> Int {
    [selection.dynamicDigest, selection.watchHistory, selection.favoriteFolders, selection.followings].filter { $0 }.count
}
func shouldRequestPersonalContextPreviewSpec() -> Bool {
    true
}
func shouldShowPersonalContextWarningSpec(hasWarning: Bool) -> Bool {
    hasWarning
}
func shouldUsePersonalContextScrollableSpec() -> Bool {
    true
}
func shouldPreservePersonalContextSelectionOnCancelSpec() -> Bool {
    true
}
func shouldShowPersonalContextChipSelectedSpec(selected: Bool) -> Bool {
    selected
}
func resolvePersonalContextDialogWidthPolicySpec() -> String {
    "resolveAppContentDialogLayoutPolicy"
}
func shouldShowPersonalContextCheckboxSpec() -> Bool {
    true
}
func shouldShowPersonalContextRetrySpec(error: String?) -> Bool {
    error != nil
}
func shouldClearPersonalContextErrorOnEditSpec() -> Bool {
    true
}
func shouldShowPersonalContextIntroSpec() -> Bool {
    true
}
func shouldEnablePersonalContextSearchSpec(hasItems: Bool) -> Bool {
    hasItems
}
func shouldUsePersonalContextCompactLayoutSpec(compact: Bool) -> Bool {
    compact
}
func shouldShowPersonalContextSaveSuccessSpec(saved: Bool) -> Bool {
    saved
}
func shouldIgnorePersonalContextToggleDuringBusySpec(isBusy: Bool) -> Bool {
    isBusy
}
func shouldUsePersonalContextSheetForComplexSpec() -> Bool {
    true
}
func shouldResetPersonalContextOnAccountSwitchSpec() -> Bool {
    true
}
func shouldShowPersonalContextSelectedCountSpec(count: Int) -> Bool {
    count > 0
}
func shouldUsePersonalContextLiveRegionModeSpec() -> String {
    "polite"
}
func shouldShowPersonalContextCancelSpec() -> Bool {
    true
}
func shouldTrackPersonalContextSettingsViewSpec() -> Bool {
    true
}
func shouldUsePersonalContextSelectionSpecAsSetSpec() -> Bool {
    true
}
func shouldShowPersonalContextDragHandleSpec() -> Bool {
    true
}
func shouldDisablePersonalContextConfirmWithoutSelectionSpec(selectedCount: Int) -> Bool {
    selectedCount == 0
}
func shouldShowPersonalContextFaqSpec() -> Bool {
    false
}
func shouldUsePersonalContextCompactChipSpec() -> Bool {
    true
}
func shouldRequestPersonalContextRecheckSpec() -> Bool {
    true
}
func shouldShowPersonalContextPrivacyLinkSpec() -> Bool {
    true
}
func shouldUsePersonalContextNoIconSpec() -> Bool {
    false
}
func shouldShowPersonalContextDividerSpec() -> Bool {
    true
}
func shouldHandlePersonalContextBackSpec() -> Bool {
    true
}
func shouldShowPersonalContextOfflineSpec() -> Bool {
    false
}
func shouldEnablePersonalContextAllSpec() -> Bool {
    true
}
func shouldUsePersonalContextSheetCornerSpec() -> Bool {
    true
}
func shouldShowPersonalContextErrorTextSpec() -> Bool {
    true
}
func shouldResetPersonalContextDialogStateSpec() -> Bool {
    true
}
func shouldShowPersonalContextHeaderSpec() -> Bool {
    true
}
func shouldUsePersonalContextStateHolderSpec() -> Bool {
    true
}
func shouldShowPersonalContextFooterSpec() -> Bool {
    true
}
func shouldUsePersonalContextDialogActionToneSpec() -> Bool {
    true
}
func shouldShowPersonalContextOverwriteHintSpec() -> Bool {
    false
}
func shouldUsePersonalContextRememberSaveableSpec() -> Bool {
    true
}
func shouldShowPersonalContextEmptySelectionSpec() -> Bool {
    true
}
func shouldBlockPersonalContextBackdropDismissSpec() -> Bool {
    false
}
func shouldShowPersonalContextLoadingOverlaySpec(isLoading: Bool) -> Bool {
    isLoading
}
func shouldUsePersonalContextThemeColorsSpec() -> Bool {
    true
}
func shouldShowPersonalContextPreviewButtonSpec() -> Bool {
    false
}
func shouldUsePersonalContextDialogSpec() -> Bool {
    true
}
func shouldShowPersonalContextSectionTitleSpec() -> Bool {
    true
}
func shouldUsePersonalContextCheckboxRowSpec() -> Bool {
    true
}
func shouldShowPersonalContextNoticeSpec() -> Bool {
    true
}
func shouldUsePersonalContextHorizontalScrollSpec() -> Bool {
    true
}
func shouldShowPersonalContextActionLabelSpec() -> Bool {
    true
}
func shouldDisablePersonalContextClearSpec(selectedCount: Int) -> Bool {
    selectedCount == 0
}
func shouldResetPersonalContextOnDialogCloseSpec() -> Bool {
    true
}