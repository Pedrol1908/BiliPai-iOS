import Foundation

/// 上游 live/LiveRoomLayout.kt 的 Swift 对照：直播间窗口布局几何（标题玻璃仅非全屏且液态玻璃开启时创建；桌面式全屏不放铰链双栏；非全屏且背景 URL 为空、封面非空、低模糊预算未强制时改用封面环境光；铰链遮挡与非桌面式全屏时走双栏枢轴布局且副栏仅非全屏存在；自定义测量：聊天面板按横屏分栏宽 = clamp(resolveLiveSplitChatPanelWidthDp(...).roundToPx(), 0, availableWidth)、竖屏覆盖聊天高度 = min(availableHeight*0.34, height-top-footer-bottomGap)、竖屏聊天底对齐底部输入上方、播放器高度按模式 16:9/满高/去状态栏导航栏高；遮罩高度 顶=状态栏+132dp 底=导航栏+280dp；背景 0.6 alpha）。
enum LiveRoomLayoutModeSpec: String {
    case portraitPanel = "PortraitPanel"
    case portraitVerticalOverlay = "PortraitVerticalOverlay"
    case landscapeSplit = "LandscapeSplit"
    case landscapeOverlay = "LandscapeOverlay"
}

let LIVE_VERTICAL_CHAT_HEIGHT_FRACTION: Float = 0.34
let LIVE_VERTICAL_CHAT_GAP_ANIMATION_MS = 180
let LIVE_VERTICAL_TOP_SCRIM_EXTRA_DP: Float = 132
let LIVE_VERTICAL_BOTTOM_SCRIM_EXTRA_DP: Float = 280
let LIVE_ROOM_BACKGROUND_ALPHA: Float = 0.6

struct LiveRoomLayoutMetricsSpec: Equatable {
    let width: Float
    let height: Float
    let statusTop: Float
    let navigationBottom: Float
    let splitLeft: Float
    let splitRight: Float
    let density: Float
    let liveInputHeightDp: Float
}

func shouldCreateLiveHeaderBackdropSpec(isFullscreen: Bool, liquidGlassEnabled: Bool) -> Bool {
    !isFullscreen && liquidGlassEnabled
}

func isLiveTabletopFullscreenSpec(isFullscreen: Bool, isTabletopPosture: Bool) -> Bool {
    isFullscreen && isTabletopPosture
}

func shouldUseLiveAmbientGlowSpec(isFullscreen: Bool, backgroundUrl: String, coverUrl: String, lowBlurBudgetForced: Bool) -> Bool {
    !isFullscreen && backgroundUrl.trimmingCharacters(in: .whitespaces).isEmpty && !coverUrl.trimmingCharacters(in: .whitespaces).isEmpty && !lowBlurBudgetForced
}

func shouldUseLiveHingePaneLayoutSpec(hasObstructingHinge: Bool, tabletopFullscreen: Bool) -> Bool {
    hasObstructingHinge && !tabletopFullscreen
}

func resolveLiveRoomPlayerHeightPxSpec(mode: LiveRoomLayoutModeSpec, width: Float, availableHeight: Float, splitPlayerHeight: Float, height: Float) -> Float {
    switch mode {
    case .portraitPanel: return min(width * 9 / 16, availableHeight)
    case .portraitVerticalOverlay: return height
    case .landscapeSplit: return splitPlayerHeight
    case .landscapeOverlay: return height
    }
}

func resolveLiveRoomPlayerYSpectSpec(mode: LiveRoomLayoutModeSpec, top: Float, statusTop: Float) -> Float {
    switch mode {
    case .portraitPanel: return top
    case .landscapeSplit: return statusTop
    case .portraitVerticalOverlay, .landscapeOverlay: return 0
    }
}

func resolveLiveRoomChatHeightPxSpec(showInteraction: Bool, isSplit: Bool, isVertical: Bool, availableHeight: Float, verticalChatMaxHeight: Float, playerHeight: Float) -> Float {
    if !showInteraction { return 0 }
    if isSplit { return availableHeight }
    if isVertical { return min((availableHeight * LIVE_VERTICAL_CHAT_HEIGHT_FRACTION).rounded(.towardZero), verticalChatMaxHeight) }
    return availableHeight - playerHeight
}

func resolveLiveRoomChatGapPxSpec(showVerticalFooter: Bool, animatedGapPx: Float) -> Float {
    showVerticalFooter ? animatedGapPx : 0
}

func resolveLiveRoomChatYSpec(isSplit: Bool, isVertical: Bool, height: Float, top: Float, footerHeight: Float, chatBottomGapPx: Float, chatHeight: Float, playerHeight: Float) -> Float {
    if isSplit { return top }
    if isVertical { return max(height - footerHeight - chatBottomGapPx - chatHeight, top) }
    return top + playerHeight
}

func resolveLiveRoomSuperChatYSpectSpec(isVertical: Bool, chatY: Float, superChatHeight: Float, top: Float) -> Float {
    isVertical ? max(chatY - superChatHeight, top) : chatY
}

func resolveLiveRoomChatInsetSpec(isVertical: Bool, superChatHeight: Float) -> Float {
    isVertical ? 0 : superChatHeight
}

func resolveLiveRoomChatXSpec(isSplit: Bool, splitLeft: Float, playerWidth: Float) -> Float {
    isSplit ? splitLeft + playerWidth : 0
}

func resolveLiveVerticalChatGapTargetDpSpec(verticalControlsVisible: Bool) -> Float {
    // 目标值由 resolveLiveVerticalChatBottomGapDp 提供，此处仅保留控制条可见性语义。
    verticalControlsVisible ? 1 : 0
}

func resolveLiveVerticalChatGapAnimationMsSpec(reduceMotion: Bool) -> Int {
    reduceMotion ? 0 : LIVE_VERTICAL_CHAT_GAP_ANIMATION_MS
}

func resolveLiveRoomScrimHeightsSpec(statusTop: Float, navigationBottom: Float) -> (top: Float, bottom: Float) {
    (statusTop + LIVE_VERTICAL_TOP_SCRIM_EXTRA_DP, navigationBottom + LIVE_VERTICAL_BOTTOM_SCRIM_EXTRA_DP)
}

func resolveLiveRoomAvailableWidthSpec(width: Float, splitLeft: Float, splitRight: Float) -> Float {
    max(width - splitLeft - splitRight, 0)
}

func resolveLiveRoomSplitPlayerHeightSpec(height: Float, statusTop: Float, navigationBottom: Float) -> Float {
    max(height - statusTop - navigationBottom, 0)
}

func resolveLiveRoomFooterHeightSpec(showVerticalFooter: Bool, inputHeightPx: Float, navigationBottom: Float, height: Float) -> Float {
    showVerticalFooter ? min(inputHeightPx + navigationBottom, height) : 0
}

func resolveLiveRoomHeaderMaxWidthSpec(isSplit: Bool, chatWidth: Float, width: Float) -> Float {
    isSplit ? chatWidth : width
}

func isLiveRoomScrimVisibleSpec(mode: LiveRoomLayoutModeSpec, isFullscreen: Bool) -> Bool {
    mode == .portraitVerticalOverlay && !isFullscreen
}