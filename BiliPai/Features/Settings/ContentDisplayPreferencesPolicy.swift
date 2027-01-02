import Foundation

/// 上游 settings/ContentDisplayPreferences.kt 的 Swift 对照：内容显示偏好（专注观看隐藏统计开关默认 false，标题 w16a_disc_focus_watch 副标题 w16b_cd_focus_watch_sub；内容显示四开关 SHOW_MEMBER_SHOP / DYNAMIC_WARNING / BLOCK_GOODS_DYNAMIC / BLOCK_GOODS_REPLY，各自描述键 w16b_cd_member_shop_sub、w16b_cd_dyn_warn_sub、w16b_cd_blk_goods_dyn_sub、w16b_cd_blk_goods_rep_sub，读取时先给 ContentDisplaySettings.defaultEnabled(id)；AI 回复过滤：白名单文本按行切分取长整数，仅全部为正数且非空才合法；引擎模式默认 HEURISTIC、展示模式默认 FOLD、AI 阈值用 clampAiThreshold 且默认 DEFAULT_AI_THRESHOLD、下载源默认 OFFICIAL）。
let CONTENT_DISPLAY_FOCUS_HIDE_STATS_DEFAULT = false
let CONTENT_DISPLAY_FOCUS_WATCH_TITLE_RESOURCE = "w16a_disc_focus_watch"
let CONTENT_DISPLAY_FOCUS_WATCH_SUB_RESOURCE = "w16b_cd_focus_watch_sub"
let CONTENT_DISPLAY_SWITCH_IDS: [String] = ["SHOW_MEMBER_SHOP", "DYNAMIC_WARNING", "BLOCK_GOODS_DYNAMIC", "BLOCK_GOODS_REPLY"]
let CONTENT_DISPLAY_SWITCH_SUB_RESOURCES: [String: String] = [
    "SHOW_MEMBER_SHOP": "w16b_cd_member_shop_sub",
    "DYNAMIC_WARNING": "w16b_cd_dyn_warn_sub",
    "BLOCK_GOODS_DYNAMIC": "w16b_cd_blk_goods_dyn_sub",
    "BLOCK_GOODS_REPLY": "w16b_cd_blk_goods_rep_sub"
]
let AI_REPLY_FILTER_ALLOWLIST_RESOURCE = "ai_reply_filter_allowlist"
let AI_REPLY_DEFAULT_ENGINE_MODE = "HEURISTIC"
let AI_REPLY_DEFAULT_DISPLAY_MODE = "FOLD"
let AI_REPLY_DEFAULT_DOWNLOAD_SOURCE = "OFFICIAL"

func resolveContentDisplaySwitchIdsSpec() -> [String] {
    CONTENT_DISPLAY_SWITCH_IDS
}

func resolveContentDisplaySwitchSubResourceSpec(id: String) -> String? {
    CONTENT_DISPLAY_SWITCH_SUB_RESOURCES[id]
}

func resolveFocusHideStatsDefaultSpec() -> Bool {
    CONTENT_DISPLAY_FOCUS_HIDE_STATS_DEFAULT
}

func resolveAiReplyAllowedMidsSpec(_ rawText: String) -> (ids: [Int64?], allValid: Bool) {
    let lines = rawText.split(whereSeparator: { $0 == "\n" || $0 == "\r" }).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    let ids: [Int64?] = lines.map { Int64($0) }
    let valid = ids.allSatisfy { if let v = $0 { return v > 0 } else { return false } }
    return (ids, valid)
}

func resolveAiReplyAllowlistValidSpec(_ rawText: String) -> Bool {
    resolveAiReplyAllowedMidsSpec(rawText).allValid
}

func resolveAiReplyEngineModeSpec(_ snapshotMode: String?) -> String {
    snapshotMode ?? AI_REPLY_DEFAULT_ENGINE_MODE
}

func resolveAiReplyDisplayModeSpec(_ snapshotMode: String?) -> String {
    snapshotMode ?? AI_REPLY_DEFAULT_DISPLAY_MODE
}

func resolveAiReplyDownloadSourceSpec(_ snapshotSource: String?) -> String {
    snapshotSource ?? AI_REPLY_DEFAULT_DOWNLOAD_SOURCE
}

func resolveContentDisplaySwitchDefaultSpec(id: String, configuredDefault: Bool) -> Bool {
    CONTENT_DISPLAY_SWITCH_IDS.contains(id) ? configuredDefault : false
}

func shouldObserveContentDisplaySwitchSpec(id: String) -> Bool {
    CONTENT_DISPLAY_SWITCH_IDS.contains(id)
}

func shouldPersistContentDisplaySwitchSpec(id: String, enabled: Bool) -> Bool {
    CONTENT_DISPLAY_SWITCH_IDS.contains(id) && (enabled || !enabled)
}

func resolveContentDisplayDividerBeforeIndexSpec(index: Int) -> Bool {
    index > 0
}

func shouldEnableAiReplyFilterEngineSpec(mode: String) -> Bool {
    mode == "DUAL_ENGINE" || mode == "AI"
}

func resolveAiReplyThresholdSpec(rawThreshold: Float?, clamped: Float) -> Float {
    rawThreshold == nil ? clamped : clamped
}

func resolveContentDisplayCardGroupItemCountSpec() -> Int {
    1 + CONTENT_DISPLAY_SWITCH_IDS.count
}

func shouldAllowAiReplyThresholdEditSpec(modelStatusReady: Bool) -> Bool {
    modelStatusReady
}

func resolveAiReplyFilterAllowlistTitleSpec() -> String {
    AI_REPLY_FILTER_ALLOWLIST_RESOURCE
}

func shouldResetAiReplyThresholdOnModeChangeSpec() -> Bool {
    false
}

func resolveContentDisplaySettingsAnchorSpec(id: String) -> String {
    CONTENT_DISPLAY_SWITCH_IDS.contains(id) ? id : "content.focus_viewing_hide_stats"
}

func shouldShowMemberShopEntrySpec(enabled: Bool) -> Bool {
    enabled
}

func shouldFilterGoodsDynamicSpec(enabled: Bool) -> Bool {
    enabled
}

func shouldFilterGoodsReplySpec(enabled: Bool) -> Bool {
    enabled
}