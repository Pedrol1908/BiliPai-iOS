import Foundation

/// 上游 video/ui/components/CommunityDanmakuPackDialog.kt 的 Swift 对照：社区弹幕屏蔽包弹层（紧凑高度判定 屏高<520dp；弹层最大高 clamp(屏高-24, 260, 620)dp；内边距与分区间距紧凑 14/8 普通 20/12；标签取前 24 个；默认排序 USAGE；分页从 1 起并记录 hasMore、加载中/加载更多与错误；重复加载由 selectedSort/selectedTag/reloadNonce 触发；支持链接导入（extractCommunityDanmakuPackId 解析）、预览包（previewPack）、从包转为屏蔽规则导入结果（convertCommunityDanmakuPackToImportResult，规则上限 MAX_COMMUNITY_PACK_RULES）并回调 onImportPack；确认/取消动作与 Dismiss 回调；面板配色由 resolveDanmakuSettingsPanelSurfaceColors 提供）。
let COMMUNITY_PACK_COMPACT_HEIGHT_THRESHOLD_DP: Float = 520
let COMMUNITY_PACK_MAX_DIALOG_HEIGHT_MIN_DP: Float = 260
let COMMUNITY_PACK_MAX_DIALOG_HEIGHT_MAX_DP: Float = 620
let COMMUNITY_PACK_COMPACT_PADDING_DP: Float = 14
let COMMUNITY_PACK_NORMAL_PADDING_DP: Float = 20
let COMMUNITY_PACK_COMPACT_SPACING_DP: Float = 8
let COMMUNITY_PACK_NORMAL_SPACING_DP: Float = 12
let COMMUNITY_PACK_TAG_LIMIT = 24
let COMMUNITY_PACK_DEFAULT_SORT = "USAGE"

func resolveCommunityPackCompactSpec(screenHeightDp: Float) -> Bool {
    screenHeightDp < COMMUNITY_PACK_COMPACT_HEIGHT_THRESHOLD_DP
}

func resolveCommunityPackMaxDialogHeightDpSpec(screenHeightDp: Float) -> Float {
    min(max(screenHeightDp - 24, COMMUNITY_PACK_MAX_DIALOG_HEIGHT_MIN_DP), COMMUNITY_PACK_MAX_DIALOG_HEIGHT_MAX_DP)
}

func resolveCommunityPackPaddingDpSpec(compact: Bool) -> Float {
    compact ? COMMUNITY_PACK_COMPACT_PADDING_DP : COMMUNITY_PACK_NORMAL_PADDING_DP
}

func resolveCommunityPackSectionSpacingDpSpec(compact: Bool) -> Float {
    compact ? COMMUNITY_PACK_COMPACT_SPACING_DP : COMMUNITY_PACK_NORMAL_SPACING_DP
}

func resolveCommunityPackTagLimitSpec(tagCount: Int) -> Int {
    min(max(tagCount, 0), COMMUNITY_PACK_TAG_LIMIT)
}

func resolveCommunityPackDefaultSortSpec() -> String {
    COMMUNITY_PACK_DEFAULT_SORT
}

func resolveCommunityPackReloadKeySpec(sort: String, tag: String, nonce: Int) -> String {
    "\(sort)|\(tag)|\(nonce)"
}

func shouldRequestCommunityPackMoreSpec(hasMore: Bool, loading: Bool, loadingMore: Bool) -> Bool {
    hasMore && !loading && !loadingMore
}

func shouldAllowCommunityPackImportSpec(previewPresent: Bool, ruleCount: Int, maxRules: Int) -> Bool {
    previewPresent && ruleCount > 0 && ruleCount <= maxRules
}

func resolveCommunityPackListStateSpec(error: String?, loading: Bool, packCount: Int) -> String {
    if loading && packCount == 0 { return "loading" }
    if error != nil && packCount == 0 { return "error" }
    if packCount == 0 { return "empty" }
    return "list"
}

func resolveCommunityPackNextPageSpec(currentPage: Int, hasMore: Bool) -> Int {
    hasMore ? currentPage + 1 : currentPage
}

func shouldShowCommunityPackLoadingMoreSpec(loadingMore: Bool) -> Bool {
    loadingMore
}

func resolveCommunityPackImportCallbackActionSpec(imported: Bool) -> String {
    imported ? "onImportPackThenDismiss" : "stay"
}

func resolveCommunityPackPanelColorSourceSpec() -> String {
    "resolveDanmakuSettingsPanelSurfaceColors"
}

func shouldStartCommunityPackLinkImportSpec(linkLoading: Bool, extractedId: String?) -> Bool {
    !linkLoading && extractedId != nil
}

func resolveCommunityPackInitialPageSpec() -> Int {
    1
}

func resolveCommunityPackSortOptionsSpec() -> [String] {
    ["USAGE"]
}

func shouldResetCommunityPackListOnFilterChangeSpec(sortChanged: Bool, tagChanged: Bool, nonceChanged: Bool) -> Bool {
    sortChanged || tagChanged || nonceChanged
}

func resolveCommunityPackPreviewStateSpec(previewPresent: Bool) -> String {
    previewPresent ? "preview" : "list"
}

func shouldUseCommunityPackLinkInputSpec() -> Bool {
    true
}