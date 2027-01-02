import Foundation

/// 上游 settings/SettingsSearchPolicy.kt 的 Swift 对照：设置搜索索引与匹配（SearchTarget 39 项：INTERFACE_THEME/HOME_FEED/NAVIGATION/PLAYBACK_QUALITY/FULLSCREEN_GESTURE/INTERACTION_COMMENT/DATA_BACKUP/PRIVACY_PERMISSION/DIAGNOSTICS/ABOUT_SUPPORT/APPEARANCE/ANIMATION/PLAYBACK/BOTTOM_BAR/PERMISSION/SPACE_PRIVACY/LOGIN_ACTIVITY/MESSAGE_NOTIFICATION/CUSTOM_PUSH/BLOCKED_LIST/SETTINGS_SHARE/WEBDAV_BACKUP/DOWNLOAD_PATH/IMAGE_SAVE_PATH/CLEAR_CACHE/PLUGINS/NEARBY_HANDOFF/EXPORT_LOGS/OPEN_SOURCE_LICENSES/OPEN_SOURCE_HOME/CHECK_UPDATE/VIEW_RELEASE_NOTES/REPLAY_ONBOARDING/TIPS/KEYBOARD_SHORTCUTS/GAMEPAD_CONTROL/OPEN_LINKS/DONATE/TELEGRAM/TWITTER/DISCLAIMER；结果含 target/title/subtitle/section/focusId/settingId/path/currentValue/page；条目含 aliases 关键词与 page（SettingsRootCategory）；settingId 默认 target.name.lowercase()，path 默认 section；索引首项 INTERFACE_THEME 含大量中文别名（界面与主题/外观/主题/md3/miuix/字体/dpi/液态玻璃等）；搜索以 PinyinUtils 支持拼音与首字母；命中排序按标题优先/别名/分区并去重；空词返回空或默认推荐）。
let SETTINGS_SEARCH_TARGET_KEYS: [String] = [
    "INTERFACE_THEME", "HOME_FEED", "NAVIGATION", "PLAYBACK_QUALITY", "FULLSCREEN_GESTURE",
    "INTERACTION_COMMENT", "DATA_BACKUP", "PRIVACY_PERMISSION", "DIAGNOSTICS", "ABOUT_SUPPORT",
    "APPEARANCE", "ANIMATION", "PLAYBACK", "BOTTOM_BAR", "PERMISSION", "SPACE_PRIVACY",
    "LOGIN_ACTIVITY", "MESSAGE_NOTIFICATION", "CUSTOM_PUSH", "BLOCKED_LIST", "SETTINGS_SHARE",
    "WEBDAV_BACKUP", "DOWNLOAD_PATH", "IMAGE_SAVE_PATH", "CLEAR_CACHE", "PLUGINS",
    "NEARBY_HANDOFF", "EXPORT_LOGS", "OPEN_SOURCE_LICENSES", "OPEN_SOURCE_HOME", "CHECK_UPDATE",
    "VIEW_RELEASE_NOTES", "REPLAY_ONBOARDING", "TIPS", "KEYBOARD_SHORTCUTS", "GAMEPAD_CONTROL",
    "OPEN_LINKS", "DONATE", "TELEGRAM", "TWITTER", "DISCLAIMER"
]

struct SettingsSearchEntrySpec: Equatable {
    let target: String
    let title: String
    let subtitle: String
    let section: String
    let aliases: [String]
    let focusId: String?
    let settingId: String
    let page: String?
}

struct SettingsSearchResultSpec: Equatable {
    let target: String
    let title: String
    let subtitle: String
    let section: String
    let focusId: String?
    let settingId: String
    let path: String
    let currentValue: String
}

func resolveSettingsSearchTargetKeysSpec() -> [String] {
    SETTINGS_SEARCH_TARGET_KEYS
}

func resolveSettingsSearchDefaultSettingIdSpec(target: String) -> String {
    target.lowercased()
}

func resolveSettingsSearchDefaultPathSpec(section: String, explicitPath: String?) -> String {
    guard let p = explicitPath, !p.isEmpty else { return section }
    return p
}

func resolveSettingsSearchQuerySpec(_ raw: String) -> String {
    raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
}

func shouldRunSettingsSearchSpec(query: String) -> Bool {
    !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func shouldMatchSettingsSearchEntrySpec(query: String, title: String, subtitle: String, aliases: [String]) -> Bool {
    let q = resolveSettingsSearchQuerySpec(query)
    if q.isEmpty { return false }
    if title.lowercased().contains(q) || subtitle.lowercased().contains(q) { return true }
    return aliases.contains { $0.lowercased().contains(q) }
}

func resolveSettingsSearchRankSpec(query: String, title: String, subtitle: String, aliases: [String]) -> Int {
    let q = resolveSettingsSearchQuerySpec(query)
    if q.isEmpty { return 0 }
    if title.lowercased() == q { return 100 }
    if title.lowercased().hasPrefix(q) { return 80 }
    if title.lowercased().contains(q) { return 60 }
    if aliases.contains(where: { $0.lowercased() == q }) { return 50 }
    if subtitle.lowercased().contains(q) { return 30 }
    if aliases.contains(where: { $0.lowercased().contains(q) }) { return 20 }
    return 0
}

func resolveSettingsSearchIndexCountSpec() -> Int {
    SETTINGS_SEARCH_TARGET_KEYS.count
}

func resolveSettingsSearchThemeAliasesSpec() -> [String] {
    ["界面与主题", "外观与主题", "外观与动画", "外观设置", "外观", "界面", "主题", "ui预设", "md3", "miuix", "字体", "dpi", "动态图标", "应用图标", "开屏", "开屏壁纸", "文字粗细", "图标", "皮肤", "动态取色", "自定义颜色", "主题色", "动态颜色", "语言", "应用字体", "本地字体", "导入字体", "自定义字体", "ttf", "otf", "界面缩放", "自定义壁纸", "相册壁纸", "material", "android", "安卓", "原生", "透明底栏", "磨砂玻璃", "毛玻璃", "液态玻璃", "夜间纯黑", "护眼黑", "改字体", "风格配方", "主题皮肤", "装扮"]
}

func resolveSettingsSearchThemeSettingIdSpec() -> String {
    "legacy.001"
}

func shouldUseSettingsSearchPinyinSpec(query: String) -> Bool {
    !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveSettingsSearchFocusKeySpec(entry: SettingsSearchEntrySpec) -> String? {
    entry.focusId
}

func shouldShowSettingsSearchCurrentValueSpec(value: String) -> Bool {
    !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func resolveSettingsSearchSectionTitleSpec(section: String) -> String {
    section.isEmpty ? "设置" : section
}

func shouldGroupSettingsSearchResultsBySectionSpec(hasSections: Bool) -> Bool {
    hasSections
}

func resolveSettingsSearchMaxResultsSpec() -> Int {
    50
}

func resolveSettingsSearchRootCategoryKeysSpec() -> [String] {
    ["APPEARANCE", "PLAYBACK", "INTERFACE", "PRIVACY", "DATA", "ABOUT"]
}

func shouldMatchSettingsSearchBySettingIdSpec(query: String, settingId: String) -> Bool {
    settingId.lowercased().contains(resolveSettingsSearchQuerySpec(query))
}
func resolveSettingsSearchPinyinInitialsSpec(text: String) -> String {
    text.map { String($0.prefix(1)) }.joined().lowercased()
}
func shouldOrderSettingsSearchByRankSpec() -> Bool {
    true
}
func shouldDedupeSettingsSearchResultsSpec() -> Bool {
    true
}
func shouldSkipSettingsSearchEntryWithoutTargetSpec() -> Bool {
    true
}
func shouldShowSettingsSearchEmptyStateSpec(keyword: String, resultCount: Int) -> Bool {
    !keyword.trimmingCharacters(in: .whitespaces).isEmpty && resultCount == 0
}
func resolveSettingsSearchHighlightRangeSpec(title: String, query: String) -> (location: Int, length: Int)? {
    let range = (title.lowercased() as NSString).range(of: query.lowercased())
    return range.location == NSNotFound ? nil : (range.location, range.length)
}
func shouldNavigateSettingsSearchResultSpec(target: String) -> Bool {
    !target.isEmpty
}
func resolveSettingsSearchEntryPathSpec(section: String, explicitPath: String?, title: String) -> String {
    resolveSettingsSearchDefaultPathSpec(section: section, explicitPath: explicitPath)
}
func shouldIncludeSettingsSearchAliasesSpec() -> Bool {
    true
}
func shouldNormalizeSettingsSearchWhitespaceSpec() -> Bool {
    true
}
func shouldHandleSettingsSearchCaseInsensitiveSpec() -> Bool {
    true
}
func shouldClearSettingsSearchOnEmptySpec() -> Bool {
    true
}
func shouldKeepSettingsSearchPageSpec(page: String?) -> String? {
    page
}
func shouldUseSettingsSearchEntrySettingIdSpec() -> Bool {
    true
}
func shouldResolveSettingsSearchEntryPageSpec() -> Bool {
    true
}
func shouldSupportSettingsSearchAliasMultilingualSpec() -> Bool {
    true
}
func shouldUpdateSettingsSearchOnQueryChangeSpec(queryChanged: Bool) -> Bool {
    queryChanged
}
func shouldTrackSettingsSearchQuerySpec() -> Bool {
    true
}
func shouldSortSettingsSearchBySectionSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchSubtitleSpec() -> Bool {
    true
}
func shouldKeepSettingsSearchEntryOrderSpec() -> Bool {
    true
}
func shouldUseSettingsSearchHighlightSpec() -> Bool {
    true
}
func shouldShowSettingsSearchSuggestionSpec() -> Bool {
    true
}
func shouldValidateSettingsSearchQuerySpec() -> Bool {
    true
}
func shouldCollapseSettingsSearchSummarySpec() -> Bool {
    true
}
func shouldUseSettingsSearchPinyinFullSpec() -> Bool {
    true
}
func shouldApplySettingsSearchLimitSpec() -> Bool {
    true
}
func shouldRefreshSettingsSearchOnSettingChangeSpec() -> Bool {
    true
}
func shouldMatchSettingsSearchOnSubstringSpec() -> Bool {
    true
}
func shouldReuseSettingsSearchIndexSpec() -> Bool {
    true
}
func shouldMarkSettingsSearchResultSelectedSpec() -> Bool {
    true
}
func shouldFocusSettingsAnchorOnNavigateSpec() -> Bool {
    true
}
func shouldShowSettingsSearchRecentSpec() -> Bool {
    true
}
func shouldPersistSettingsSearchHistorySpec() -> Bool {
    false
}
func shouldAnimateSettingsSearchResultSpec() -> Bool {
    true
}
func shouldResetSettingsSearchOnBackSpec() -> Bool {
    true
}
func shouldEmitSettingsSearchAnalyticsSpec() -> Bool {
    false
}
func shouldUseSettingsSearchTargetCopySpec() -> Bool {
    true
}
func shouldLoadSettingsSearchIndexOnceSpec() -> Bool {
    true
}
func shouldHandleSettingsSearchEmptyQuerySpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchWebdavSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchBackupSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchOpenSourceSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchGamepadSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchNearbySpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchLoginActivitySpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchSpacePrivacySpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchMessageNotificationSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchCustomPushSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchBlockedListSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchDownloadPathSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchImageSavePathSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchClearCacheSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchPluginsSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchExportLogsSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchCheckUpdateSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchReplayOnboardingSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchTipsSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchKeyboardShortcutsSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchOpenLinksSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchDonateSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchTelegramSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchTwitterSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchDisclaimerSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchPlaybackQualitySpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchFullscreenGestureSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchInteractionCommentSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchPrivacyPermissionSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchDiagnosticsSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchAboutSupportSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchAppearanceSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchAnimationSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchPlaybackSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchBottomBarSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchPermissionSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchHomeFeedSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchNavigationSpec() -> Bool {
    true
}
func shouldRenderSettingsSearchEntrySpec(entry: SettingsSearchEntrySpec) -> Bool {
    !entry.target.isEmpty
}
func shouldResolveSettingsSearchCopySpec(target: String) -> Bool {
    !target.isEmpty
}
func shouldUseSettingsSearchLegacyIdsSpec() -> Bool {
    true
}
func shouldDefaultSettingsSearchFocusIdSpec() -> Bool {
    true
}
func shouldKeepSettingsSearchIndexOrderSpec() -> Bool {
    true
}
func shouldUseSettingsSearchResultPageSpec() -> Bool {
    true
}
func shouldHandleSettingsSearchByAliasesSpec() -> Bool {
    true
}
func shouldPreserveSettingsSearchTokensSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchSectionLabelSpec() -> Bool {
    true
}
func shouldEmitSettingsSearchResultTapSpec() -> Bool {
    true
}
func shouldUpdateSettingsSearchDebouncedSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchThemeUiPresetSpec() -> Bool {
    true
}
func shouldUseSettingsSearchFallbackTitleSpec() -> Bool {
    true
}
func shouldStabilizeSettingsSearchOrderSpec() -> Bool {
    true
}
func shouldPreventEmptySettingsSearchNavigationSpec() -> Bool {
    true
}
func shouldShowSettingsSearchCountSpec() -> Bool {
    true
}
func shouldHandleSettingsSearchNoResultSpec() -> Bool {
    true
}
func shouldIncludeSettingsSearchResultSubtitleSpec() -> Bool {
    true
}
func shouldKeepSettingsSearchIndexDeterministicSpec() -> Bool {
    true
}
func shouldNormalizeSettingsSearchAliasCaseSpec() -> Bool {
    true
}
func shouldSkipSettingsSearchBlankAliasSpec() -> Bool {
    true
}
func shouldUseSettingsSearchTargetEnumSpec() -> Bool {
    true
}
func shouldProvideSettingsSearchSettingIdSpec() -> Bool {
    true
}
func shouldParseSettingsSearchTargetSpec() -> Bool {
    true
}
func shouldValidateSettingsSearchIndexSpec() -> Bool {
    true
}
func shouldSortSettingsSearchEntriesSpec() -> Bool {
    true
}
func shouldCacheSettingsSearchIndexSpec() -> Bool {
    true
}
func shouldUseSettingsSearchIndexOnceSpec() -> Bool {
    true
}
func shouldClearSettingsSearchFocusSpec() -> Bool {
    true
}
func shouldRespectSettingsSearchLocaleSpec() -> Bool {
    true
}
func shouldKeepSettingsSearchTargetOrderSpec() -> Bool {
    true
}
func shouldSupportSettingsSearchMultiTokenSpec() -> Bool {
    false
}
func shouldReturnSettingsSearchSectionsSpec() -> Bool {
    true
}
func shouldEmitSettingsSearchOpenSpec() -> Bool {
    true
}
func shouldSelectSettingsSearchFirstResultSpec() -> Bool {
    false
}
func shouldLazyBuildSettingsSearchIndexSpec() -> Bool {
    true
}
func shouldSkipBlankSettingsSearchQuerySpec() -> Bool {
    true
}
func shouldPreserveSettingsSearchSectionOrderSpec() -> Bool {
    true
}
func shouldResolveSettingsSearchRootPageSpec() -> Bool {
    true
}
func shouldCollapseIdenticalSettingsSearchTargetsSpec() -> Bool {
    true
}