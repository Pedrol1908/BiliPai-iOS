import Foundation

/// 上游 search/SearchLandingUi.kt 的 Swift 对照：搜索落地页（关键词区块显示/隐藏切换文案与无障碍描述、§hl§/§/hl§ 高亮标记包裹与紧凑操作阈值）。
let SEARCH_HIGHLIGHT_START_TOKEN = "§hl§"
let SEARCH_HIGHLIGHT_END_TOKEN = "§/hl§"

func resolveSearchKeywordSectionToggleLabelSpec(enabled: Bool) -> String { enabled ? "隐藏" : "显示" }

func shouldShowSearchKeywordSectionVisibilityToggleSpec(hasToggleHandler: Bool) -> Bool { hasToggleHandler }

func resolveSearchKeywordSectionToggleContentDescriptionSpec(enabled: Bool, title: String) -> String {
    resolveSearchKeywordSectionToggleLabelSpec(enabled: enabled) + title
}

func shouldUseCompactSearchSectionActionsSpec(widthDp: Int, fontScale: Float) -> Bool {
    widthDp < 360 || fontScale > 1.2
}

func wrapSearchHighlightTokensSpec(keyword: String) -> String {
    let trimmed = keyword.trimmingCharacters(in: .whitespacesAndNewlines)
    return trimmed.isEmpty ? "" : SEARCH_HIGHLIGHT_START_TOKEN + trimmed + SEARCH_HIGHLIGHT_END_TOKEN
}

func resolveSearchKeywordSectionColumnsSpec(widthDp: Int) -> Int {
    if widthDp >= 600 { return 2 }
    return 1
}