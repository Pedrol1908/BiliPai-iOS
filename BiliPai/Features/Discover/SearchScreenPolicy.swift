import Foundation

/// 上游 search/SearchScreen.kt 的 Swift 对照：搜索页布局与样式策略（热门区显隐：热门条目数>0 且热门搜索开启；热门表头显隐：条目数>0；顶部栏布局：无内联热门切换、占位最多 1 行；输入行高 20sp；顶栏垂直内边距 4dp 与玻璃/结果态无关；行最小高 = max(48, 输入高) + 垂直内边距；输入高 = max(最小高, ceil(max(行高, 字号) + 8))；Miuix 输入框最小高取原生默认并与传入最小高取大，避免切换材质顶栏跳变；表头下划线样式时省略前置图标；表头颜色三态：壁纸可见用保护色、启用模糊用透明、否则表面色乘透明度；表头模糊需请求开启且 haze 可用且无壁纸；纯色顶栏条件为未请求头部模糊且未请求渐进模糊；组件间距：MATERIAL3 为 16/8/0/12，MIUIX 为 12/8/0/8；搜索类型网格判定、文章卡片竖排判定列数>1、回到顶部显隐、提交词去空白、默认筛选页签顺序、分页与类型互转、结果页状态解析、结果列表项键）。
let SEARCH_SCREEN_SPEC_INPUT_LINE_HEIGHT_SP = 20
let SEARCH_SCREEN_SPEC_TOP_BAR_VERTICAL_PADDING_DP = 4

struct SearchScreenSpecTopBarLayout: Equatable {
    let showInlineHotToggle: Bool
    let placeholderMaxLines: Int
}

struct SearchScreenSpecComponentSpacing: Equatable {
    let horizontalPaddingDp: Int
    let resultRailHorizontalPaddingDp: Int
    let rowVerticalPaddingDp: Int
    let actionGapDp: Int
}

func shouldShowSearchScreenSpecHotSection(hotItemCount: Int, hotSearchEnabled: Bool) -> Bool {
    hotSearchEnabled && hotItemCount > 0
}

func shouldShowSearchScreenSpecHotHeader(hotItemCount: Int, hotSearchEnabled: Bool) -> Bool {
    hotItemCount > 0
}

func resolveSearchScreenSpecTopBarLayout() -> SearchScreenSpecTopBarLayout {
    SearchScreenSpecTopBarLayout(showInlineHotToggle: false, placeholderMaxLines: 1)
}

func resolveSearchScreenSpecTopBarVerticalPadding(liquidGlassEnabled: Bool, showResults: Bool) -> Int {
    SEARCH_SCREEN_SPEC_TOP_BAR_VERTICAL_PADDING_DP
}

func resolveSearchScreenSpecTopBarRowMinHeight(inputHeightDp: Int, verticalPaddingDp: Int = SEARCH_SCREEN_SPEC_TOP_BAR_VERTICAL_PADDING_DP) -> Int {
    max(48, inputHeightDp) + verticalPaddingDp
}

func resolveSearchScreenSpecInputHeightDp(minHeightDp: Int, lineHeightDp: Float, fontSizeDp: Float) -> Int {
    max(minHeightDp, Int(ceil(max(lineHeightDp, fontSizeDp) + 8)))
}

func shouldOmitSearchScreenSpecInputLeadingIcon(tabPresentation: String) -> Bool {
    tabPresentation == "MATERIAL_UNDERLINE"
}

func resolveSearchScreenSpecHeaderColorKey(globalWallpaperVisible: Bool, useHeaderBlur: Bool) -> String {
    if globalWallpaperVisible { return "protective" }
    if useHeaderBlur { return "transparent" }
    return "surfaceAlpha"
}

func shouldUseSearchScreenSpecTopBarHeaderBlur(headerBlurRequested: Bool, hazeSourceEnabled: Bool, globalWallpaperVisible: Bool) -> Bool {
    headerBlurRequested && hazeSourceEnabled && !globalWallpaperVisible
}

func shouldUseSearchScreenSpecSolidTopChrome(headerBlurRequested: Bool, progressiveBlurRequested: Bool) -> Bool {
    !headerBlurRequested && !progressiveBlurRequested
}

func resolveSearchScreenSpecComponentSpacing(uiStyle: String) -> SearchScreenSpecComponentSpacing {
    uiStyle == "MIUIX" ? SearchScreenSpecComponentSpacing(horizontalPaddingDp: 12, resultRailHorizontalPaddingDp: 8, rowVerticalPaddingDp: 0, actionGapDp: 8) : SearchScreenSpecComponentSpacing(horizontalPaddingDp: 16, resultRailHorizontalPaddingDp: 8, rowVerticalPaddingDp: 0, actionGapDp: 12)
}

func resolveSearchScreenSpecSubmitKeyword(_ raw: String) -> String {
    raw.trimmingCharacters(in: .whitespacesAndNewlines)
}

func shouldApplySearchScreenSpecInitialKeyword(initialKeyword: String?, alreadyApplied: Bool) -> Bool {
    guard let initialKeyword = initialKeyword, !alreadyApplied else { return false }
    return !initialKeyword.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
}

func shouldUseSearchScreenSpecVerticalArticleCard(gridColumns: Int) -> Bool {
    gridColumns > 1
}

func resolveSearchScreenSpecResultItemKey(kind: String, id: String, fallback: String) -> String {
    kind + ":" + (id.isEmpty ? fallback : id)
}