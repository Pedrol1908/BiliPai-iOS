import Foundation

/// 上游 video/ui/components/PlayerEpisodeMenu.kt 的 Swift 对照：播放器选集/选源弹层（PlayerEpisodeSourceMenu 承接 externalPlaylistTitle、onDismiss、分P点击、外部列表点击、isFullscreen、anchorBounds 与玻璃来源；弹层标题 w9v_episodes 且 showTitle=false；放置策略：有锚点用 ANCHOR_END，否则全屏用 END_BOTTOM，否则 CENTER；两个选项：分P列表 w9v_part_list 与外部列表标题，选中态 false，点击先关闭再回调；PlayerEpisodeMenu 接收 pages、currentPageIndex、ugcSeason、currentBvid、currentCid、onDismiss、onPageSelect、可选 onEpisodeSelect、isFullscreen、playerBounds、cover、isReversed 与 onReverse；页签/列表使用 AppThemeAdaptiveTabRow（SECONDARY 角色）与 LazyColumn，带滚动边界触感与状态栏回顶、滚动回顶工具；列表项使用 appCombinedClickable 与 selected 语义，封面用 PageAwareAsyncImage，时长标签用 VideoCardCoverDurationText；支持反向排序开关；弹层使用 Popup + PopupPositionProvider 按锚点定位；玻璃配置通过 LocalAppThemeConfig 读取）。
let EPISODE_MENU_TITLE_RESOURCE = "w9v_episodes"
let EPISODE_MENU_PARTS_RESOURCE = "w9v_part_list"

enum PlayerEpisodeMenuPlacementSpec: String {
    case anchorEnd = "ANCHOR_END"
    case endBottom = "END_BOTTOM"
    case center = "CENTER"
}

func resolveEpisodeSourceMenuPlacementSpec(hasAnchorBounds: Bool, isFullscreen: Bool) -> PlayerEpisodeMenuPlacementSpec {
    if hasAnchorBounds { return .anchorEnd }
    return isFullscreen ? .endBottom : .center
}

func resolveEpisodeSourceMenuOptionsSpec(externalPlaylistTitle: String) -> [String] {
    ["w9v_part_list", externalPlaylistTitle]
}

func resolveEpisodeSourceMenuOptionCountSpec() -> Int {
    2
}

func shouldShowEpisodeSourceMenuTitleSpec() -> Bool {
    false
}

func resolveEpisodeMenuTitleResourceSpec() -> String {
    EPISODE_MENU_TITLE_RESOURCE
}

func shouldShowEpisodeMenuSeasonTabSpec(hasSeason: Bool) -> Bool {
    hasSeason
}

func shouldShowEpisodeMenuPagesTabSpec(pageCount: Int) -> Bool {
    pageCount > 1
}

func resolveEpisodeMenuTabRoleSpec() -> String {
    "SECONDARY"
}

func shouldShowEpisodeMenuReverseActionSpec(hasHandler: Bool) -> Bool {
    hasHandler
}

func resolveEpisodeMenuReverseOrderSpec(pages: [Int], isReversed: Bool) -> [Int] {
    isReversed ? pages.reversed() : pages
}

func shouldSelectEpisodePageSpec(targetIndex: Int, currentIndex: Int, isReversed: Bool) -> Bool {
    targetIndex != currentIndex
}

func resolveEpisodeMenuSectionKeysSpec(isReversed: Bool) -> [String] {
    isReversed ? ["reversed"] : ["normal"]
}

func shouldDismissEpisodeMenuOnSelectSpec() -> Bool {
    true
}

func shouldUseEpisodeMenuPopupSpec() -> Bool {
    true
}

func shouldEnableEpisodeMenuScrollBoundaryHapticsSpec() -> Bool {
    true
}

func resolveEpisodeMenuPopupRoleSpec() -> String {
    "popup"
}

func shouldShowEpisodeMenuCurrentIndicatorSpec(pageIndex: Int, currentIndex: Int) -> Bool {
    pageIndex == currentIndex
}

func shouldKeepEpisodeMenuVisibleForCurrentSpec(currentIndex: Int, pageCount: Int) -> Bool {
    currentIndex >= 0 && currentIndex < pageCount
}

func shouldUseEpisodeMenuGlassSourceSpec(hasGlassSource: Bool) -> Bool {
    hasGlassSource
}

func resolveEpisodeMenuDismissActionSpec() -> String {
    "onDismiss"
}

func shouldShowEpisodeMenuPartCoverSpec(coverNonEmpty: Bool) -> Bool {
    coverNonEmpty
}

func shouldReverseEpisodeMenuOnToggleSpec(current: Bool) -> Bool {
    !current
}

func resolveEpisodeMenuCurrentKeySpec(currentBvid: String, currentCid: Int64) -> String {
    "\(currentBvid):\(currentCid)"
}

func shouldShowEpisodeMenuDurationSpec(durationSec: Int) -> Bool {
    durationSec > 0
}

func shouldEnableEpisodeMenuPageClickSpec(pageIndex: Int, currentIndex: Int, hasHandler: Bool) -> Bool {
    hasHandler && pageIndex >= 0
}

func shouldApplyEpisodeMenuCombinedClickableSpec() -> Bool {
    true
}

func shouldShowEpisodeMenuUgcSeasonSpec(episodeCount: Int) -> Bool {
    episodeCount > 0
}

func shouldCloseEpisodeMenuOnBackdropSpec() -> Bool {
    true
}