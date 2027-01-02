import Foundation

/// 上游 plugin/QuickContentFilterOverlay.kt 的 Swift 对照：快速内容屏蔽两级交互（反馈胶囊 5000ms 自动消失；有全局公告控制器时由公告条展示 w15_qf_title 动作项并在退出时撤销公告，否则本地 5 秒计时并弹底部卡片：最大宽 460dp、surfaceContainerHigh、tonal 4dp/shadow 6dp、内边距 14/6/6/6 间距 6、图标 18dp、关闭按钮 32dp 内 16dp、w15_qf_close_tip；点击「精细屏蔽」先关反馈再开编辑；编辑面板三匹配模式：包含即屏蔽 w15_qf_mode_contains/…_hint、精准匹配 w15_qf_mode_exact（前缀 = 或 regex: 或含 + 的原样，其余加 =）、同时包含 w15_qf_mode_all（显式项原样，多个普通词合并为一串以 + 连接，仅 1 个普通词则原样）；自定义词按换行与中英文逗号切分去空白，候选词与自定义词按小写去重；可执行条件 =（有关键词且范围非空）或 拉黑 UP 或 选中动态类型快捷项；编辑初始范围取 target.defaultScope，默认匹配模式 CONTAINS）。
let QUICK_FILTER_FEEDBACK_MS = 5000
let QUICK_FILTER_CARD_MAX_WIDTH_DP: Float = 460
let QUICK_FILTER_CARD_TONAL_ELEVATION_DP: Float = 4
let QUICK_FILTER_CARD_SHADOW_ELEVATION_DP: Float = 6
let QUICK_FILTER_CARD_PADDING_START_DP: Float = 14
let QUICK_FILTER_CARD_PADDING_END_DP: Float = 6
let QUICK_FILTER_CARD_PADDING_V_DP: Float = 6
let QUICK_FILTER_CARD_SPACING_DP: Float = 6
let QUICK_FILTER_CARD_ICON_DP: Float = 18
let QUICK_FILTER_CLOSE_BUTTON_DP: Float = 32
let QUICK_FILTER_CLOSE_ICON_DP: Float = 16
let QUICK_FILTER_BOTTOM_INSET_EXTRA_DP: Float = 12
let QUICK_FILTER_EDGE_PADDING_DP: Float = 16
let QUICK_FILTER_TITLE_RESOURCE = "w15_qf_title"
let QUICK_FILTER_CLOSE_TIP_RESOURCE = "w15_qf_close_tip"
let QUICK_FILTER_MODE_CONTAINS_RESOURCE = "w15_qf_mode_contains"
let QUICK_FILTER_MODE_CONTAINS_HINT_RESOURCE = "w15_qf_mode_contains_hint"
let QUICK_FILTER_MODE_EXACT_RESOURCE = "w15_qf_mode_exact"
let QUICK_FILTER_MODE_EXACT_HINT_RESOURCE = "w15_qf_mode_exact_hint"
let QUICK_FILTER_MODE_ALL_RESOURCE = "w15_qf_mode_all"
let QUICK_FILTER_MODE_ALL_HINT_RESOURCE = "w15_qf_mode_all_hint"

enum QuickKeywordMatchModeSpec: String {
    case contains = "CONTAINS"
    case exact = "EXACT"
    case allOf = "ALL_OF"
}

func resolveQuickFilterFeedbackModeSpec(hasBulletinController: Bool, hasFeedback: Bool, editing: Bool) -> String {
    if !hasFeedback || editing { return "hidden" }
    return hasBulletinController ? "bulletin" : "localPill"
}

func resolveQuickFilterAutoDismissMsSpec() -> Int {
    QUICK_FILTER_FEEDBACK_MS
}

func resolveQuickFilterPillBottomPaddingSpec(bottomInset: Float) -> Float {
    bottomInset + QUICK_FILTER_BOTTOM_INSET_EXTRA_DP
}

func resolveQuickFilterSheetInitialStateSpec(defaultScopeKey: String, matchMode: String = "CONTAINS") -> (selectedScopes: [String], mode: String, blockAuthor: Bool, saving: Bool) {
    ([defaultScopeKey], matchMode, false, false)
}

func resolveQuickFilterCustomKeywordsSpec(_ text: String) -> [String] {
    let separators = CharacterSet(charactersIn: ",，\n\r")
    return text.components(separatedBy: separators).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
}

func resolveQuickFilterRawKeywordsSpec(selectedCandidates: [String], customKeywords: [String]) -> [String] {
    var seen = Set<String>()
    var out: [String] = []
    for raw in selectedCandidates + customKeywords {
        let key = raw.lowercased()
        if seen.contains(key) { continue }
        seen.insert(key)
        out.append(raw)
    }
    return out
}

func resolveQuickFilterFormattedKeywordsSpec(rawKeywords: [String], mode: String) -> [String] {
    if rawKeywords.isEmpty { return [] }
    switch mode {
    case "EXACT":
        return rawKeywords.map { word in
            let lower = word.lowercased()
            if word.hasPrefix("=") || lower.hasPrefix("regex:") || word.contains("+") { return word }
            return "=" + word
        }
    case "ALL_OF":
        var explicit: [String] = []
        var plain: [String] = []
        for word in rawKeywords {
            let lower = word.lowercased()
            if word.hasPrefix("=") || lower.hasPrefix("regex:") || word.contains("+") { explicit.append(word) }
            else { plain.append(word) }
        }
        if plain.count >= 2 { return explicit + [plain.joined(separator: "+")] }
        return explicit + plain
    default:
        return rawKeywords
    }
}

func resolveQuickFilterHasActionSpec(formattedKeywords: [String], selectedScopesCount: Int, blockAuthor: Bool, dynamicShortcutsCount: Int) -> Bool {
    (!formattedKeywords.isEmpty && selectedScopesCount > 0) || blockAuthor || dynamicShortcutsCount > 0
}

func shouldShowQuickFilterEditorSpec(editingTargetPresent: Bool) -> Bool {
    editingTargetPresent
}

func resolveQuickFilterModeLabelResourceSpec(mode: String) -> String {
    switch mode {
    case "EXACT": return QUICK_FILTER_MODE_EXACT_RESOURCE
    case "ALL_OF": return QUICK_FILTER_MODE_ALL_RESOURCE
    default: return QUICK_FILTER_MODE_CONTAINS_RESOURCE
    }
}

func resolveQuickFilterModeHintResourceSpec(mode: String) -> String {
    switch mode {
    case "EXACT": return QUICK_FILTER_MODE_EXACT_HINT_RESOURCE
    case "ALL_OF": return QUICK_FILTER_MODE_ALL_HINT_RESOURCE
    default: return QUICK_FILTER_MODE_CONTAINS_HINT_RESOURCE
    }
}

func shouldHideQuickFilterFeedbackWhileEditingSpec(editing: Bool) -> Bool {
    editing
}

func resolveQuickFilterDismissOrderSpec(openEditorFromFeedback: Bool) -> [String] {
    openEditorFromFeedback ? ["dismissFeedback", "openEditor"] : ["dismissFeedback"]
}

func resolveQuickFilterBulletinDurationMsSpec() -> Int {
    QUICK_FILTER_FEEDBACK_MS
}