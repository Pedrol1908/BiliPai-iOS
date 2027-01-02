import Foundation

/// 上游 settings/highlights/UpdateHighlightPolicy.kt 的 Swift 对照：更新亮点（9 条上限、18 种动作/27 种图标、历史水位与首装基线、最新版筛选、自动弹出/保持/首页路由门控、展示版本号与 3 个纪念版标签、1800ms 空闲延迟与可预览/已启用判定）。
let MAX_RELEASE_HIGHLIGHTS = 9
let AUTOMATIC_UPDATE_HIGHLIGHTS_IDLE_DELAY_MS: Int64 = 1800

let UPDATE_HIGHLIGHT_ACTIONS_SPEC: [String] = [
    "PREVIEW_CMF", "OPEN_DONATE", "REVIEW_AGREEMENT", "OPEN_PLUGINS_SETTINGS", "OPEN_DOWNLOAD_LIST",
    "OPEN_ICON_SETTINGS", "OPEN_LISTEN_VIDEO", "OPEN_PERSONAL_RECAP", "OPEN_WATCH_LATER",
    "OPEN_CUSTOM_PUSH_SETTINGS", "OPEN_PLAYBACK_SETTINGS", "OPEN_DECODER_SETTINGS", "OPEN_APPEARANCE_SETTINGS",
    "OPEN_IMAGE_DISPLAY_SETTINGS", "OPEN_HOME_SETTINGS", "OPEN_BOTTOM_BAR_SETTINGS", "OPEN_STORAGE_SETTINGS", "OPEN_SETTINGS"
]

let UPDATE_HIGHLIGHT_ICONS_SPEC: [String] = [
    "SPEED", "CONTENT_CUT", "CAST", "WIDGETS", "AUTO_FIX_HIGH", "CLEANING_SERVICES", "PALETTE", "FAVORITE",
    "DOWNLOAD", "HEADPHONES", "HISTORY", "WATCH_LATER", "NOTIFICATIONS", "PLAY_CIRCLE", "HOME", "TUNE",
    "FOLDABLE_HINGE", "PREDICTIVE_BACK_GESTURE", "VIDEO_COMPANION", "PLAYBACK_QUEUE", "CREATOR_PROFILE",
    "TOGGLE_SWITCH", "TRANSITION_CURVE", "CHAPTER_SEGMENTS", "NETWORK_SHIELD", "SEARCH", "SWIPE_COLLAPSE"
]

struct UpdateHighlightSpec: Equatable {
    let id: String
    let introducedVersionCode: Int
    let title: String
    let descriptionText: String
    var action: String? = nil
    var badge: String? = nil
    var actionLabel: String? = nil
    var icon: String? = nil
}

struct UpdateHighlightHistorySpec: Equatable {
    var lastVersionCode: Int = 0
    var pendingIds: Set<String> = []
    var handledIds: Set<String> = []
}

func latestReleaseHighlightsSpec(versionCode: Int, catalog: [UpdateHighlightSpec]) -> [UpdateHighlightSpec] {
    let available = catalog.filter { $0.introducedVersionCode <= versionCode }
    guard let latest = available.map({ $0.introducedVersionCode }).max() else { return [] }
    return Array(available.filter { $0.introducedVersionCode == latest }.prefix(MAX_RELEASE_HIGHLIGHTS))
}

func prepareUpdateHighlightsSpec(history: UpdateHighlightHistorySpec, currentVersionCode: Int, isExistingInstall: Bool, catalog: [UpdateHighlightSpec]) -> UpdateHighlightHistorySpec {
    if currentVersionCode <= history.lastVersionCode { return history }
    let previous = history.lastVersionCode
    let candidates = Set(catalog.filter { $0.introducedVersionCode <= currentVersionCode && (previous == 0 || $0.introducedVersionCode > previous) }.map { $0.id })
    if previous == 0 && !isExistingInstall {
        return UpdateHighlightHistorySpec(lastVersionCode: currentVersionCode, pendingIds: [], handledIds: history.handledIds.union(candidates))
    }
    var next = history
    next.lastVersionCode = currentVersionCode
    next.pendingIds = history.pendingIds.union(candidates).subtracting(history.handledIds)
    return next
}

func resolveAutomaticReleaseHighlightsSpec(versionCode: Int, pendingIds: Set<String>, catalog: [UpdateHighlightSpec], canPreview: (UpdateHighlightSpec) -> Bool, isAlreadyEnabled: (UpdateHighlightSpec) -> Bool) -> [UpdateHighlightSpec] {
    let highlights = latestReleaseHighlightsSpec(versionCode: versionCode, catalog: catalog).filter { canPreview($0) && !isAlreadyEnabled($0) }
    if highlights.contains(where: { pendingIds.contains($0.id) }) { return highlights }
    return []
}

func formatDisplayVersionNameSpec(_ versionName: String) -> String {
    let trimmed = versionName.trimmingCharacters(in: .whitespacesAndNewlines)
    let beforeDash = trimmed.split(separator: "-", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? trimmed
    return beforeDash.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? trimmed : beforeDash
}

func resolveReleaseEditionLabelSpec(displayVersionName: String) -> String? {
    switch displayVersionName {
    case "0.10.7": return "一周年特别纪念版"
    case "0.15.4": return "圣诞节特别更新"
    case "0.16.3": return "2027 新年祝福"
    default: return nil
    }
}

func shouldTriggerAutomaticUpdateHighlightsSpec(allowAutomatic: Bool, isResumed: Bool, isWindowFocused: Bool, isFeedScrolling: Bool = false, isCompanionActive: Bool = false, isOverlayOrSearchActive: Bool = false) -> Bool {
    allowAutomatic && isResumed && isWindowFocused && !isFeedScrolling && !isCompanionActive && !isOverlayOrSearchActive
}

func shouldKeepAutomaticUpdateHighlightsVisibleSpec(allowAutomatic: Bool, isResumed: Bool, isCompanionActive: Bool = false, isOverlayOrSearchActive: Bool = false) -> Bool {
    allowAutomatic && isResumed && !isCompanionActive && !isOverlayOrSearchActive
}

func isHomeRouteForAutomaticHighlightsSpec(isMainHostTop: Bool, isHomeBottomTab: Bool, currentRoute: String?, homeRoute: String) -> Bool {
    (isMainHostTop && isHomeBottomTab) || currentRoute == homeRoute
}

func canPreviewUpdateHighlightSpec(action: String?, uiStyleIsMaterial3: Bool, colorSourceIsCustom: Bool) -> Bool {
    if action == "PREVIEW_CMF" { return uiStyleIsMaterial3 && colorSourceIsCustom }
    return true
}

func isUpdateHighlightAlreadyEnabledSpec(action: String?, uiStyleIsMaterial3: Bool, colorSourceIsCustom: Bool, seedPaletteStyleEnabled: Bool, colorStyleIsCmf: Bool) -> Bool {
    if action == "PREVIEW_CMF" {
        return canPreviewUpdateHighlightSpec(action: action, uiStyleIsMaterial3: uiStyleIsMaterial3, colorSourceIsCustom: colorSourceIsCustom) && !seedPaletteStyleEnabled && colorStyleIsCmf
    }
    return false
}