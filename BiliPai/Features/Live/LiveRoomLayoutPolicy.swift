import Foundation

/// 上游 live/LiveRoomLayoutPolicy.kt 的 Swift 对照：直播房间方向/布局模式（竖屏面板、竖向浮层、横屏分栏/浮层）、互动窗口尺寸与开播时长。
let LIVE_INPUT_HEIGHT_DP = 70
let LIVE_CHAT_INPUT_GAP_DP = 55
let LIVE_VERTICAL_CHAT_IDLE_GAP_DP = 8
let LIVE_VERTICAL_CHAT_CONTROLS_GAP_DP = 76
let LIVE_SPLIT_CHAT_MAX_WIDTH_DP = 400
let LIVE_SPLIT_VIDEO_MIN_FRACTION: Float = 0.56
let LIVE_SPLIT_VIDEO_MAX_FRACTION: Float = 0.70
let LIVE_INTERACTION_WINDOW_ALPHA_PRESETS: [Float] = [0.95, 0.76, 0.56, 0.38]

enum LiveRoomLayoutMode: String, Equatable {
    case portraitPanel = "PortraitPanel"
    case portraitVerticalOverlay = "PortraitVerticalOverlay"
    case landscapeSplit = "LandscapeSplit"
    case landscapeOverlay = "LandscapeOverlay"
}

enum LiveRequestedOrientationMode: String, Equatable {
    case unspecified = "Unspecified"
    case sensorLandscape = "SensorLandscape"
    case sensorPortrait = "SensorPortrait"
    case portrait = "Portrait"
}

enum LiveAppOrientationPolicy: String, Equatable {
    case auto = "AUTO"
    case lockLandscape = "LOCK_LANDSCAPE"
    case followSystem = "FOLLOW_SYSTEM"
}

struct LiveDisplayContextInput: Equatable {
    var usesInWindowFullscreen: Bool = false
    var isInMultiWindowMode: Bool = false
    var isTabletDevice: Bool = false
    var isFoldableCoverWindow: Bool = false
    var shouldUsePhonePlayerOrientation: Bool = true
}

func resolveLiveRequestedOrientationMode(displayContext: LiveDisplayContextInput, isFullscreen: Bool, isPortraitLive: Bool = false, appOrientationPolicy: LiveAppOrientationPolicy = .auto) -> LiveRequestedOrientationMode {
    if displayContext.usesInWindowFullscreen { return .unspecified }
    if appOrientationPolicy == .lockLandscape {
        if displayContext.isInMultiWindowMode { return .unspecified }
        return (isFullscreen && isPortraitLive) ? .sensorPortrait : .sensorLandscape
    }
    if appOrientationPolicy == .followSystem {
        if displayContext.isInMultiWindowMode || !isFullscreen { return .unspecified }
        return isPortraitLive ? .sensorPortrait : .sensorLandscape
    }
    if !displayContext.shouldUsePhonePlayerOrientation {
        if displayContext.isInMultiWindowMode || isPortraitLive { return .unspecified }
        return isFullscreen ? .sensorLandscape : .unspecified
    }
    if isFullscreen && isPortraitLive { return .sensorPortrait }
    if isFullscreen { return .sensorLandscape }
    return .portrait
}

func shouldPresentLiveAsPortrait(isPortraitStream: Bool, fullscreenRequested: Bool, retainLandscapeFullscreen: Bool) -> Bool {
    isPortraitStream && !(fullscreenRequested && retainLandscapeFullscreen)
}

/// 方向驱动的全屏先等待窗口到达目标方向，避免在旋转前先铺满竖屏；平板/窗口内全屏直接呈现。
func shouldPresentLiveFullscreen(fullscreenRequested: Bool, isLandscape: Bool, orientationMode: LiveRequestedOrientationMode, waitForOrientationMatch: Bool = true) -> Bool {
    if !fullscreenRequested { return false }
    if !waitForOrientationMatch { return true }
    switch orientationMode {
    case .sensorLandscape: return isLandscape
    case .sensorPortrait, .portrait: return !isLandscape
    case .unspecified: return true
    }
}

func resolveLiveRoomLayoutMode(isLandscape: Bool, isTablet: Bool, isFullscreen: Bool, isPortraitLive: Bool, hasObstructingHinge: Bool = false) -> LiveRoomLayoutMode {
    if hasObstructingHinge { return isFullscreen ? .landscapeOverlay : .landscapeSplit }
    if isFullscreen && isPortraitLive && !isLandscape { return .portraitVerticalOverlay }
    if isFullscreen { return .landscapeOverlay }
    if isLandscape { return .landscapeSplit }
    if isPortraitLive { return .portraitVerticalOverlay }
    return .portraitPanel
}

/// 横向窗口保留右侧互动区，视频占比随窗口宽高变化，互动区最多 400dp。
func resolveLiveSplitChatPanelWidthDp(screenWidthDp: Int, contentPaddingDp: Int = 0, screenHeightDp: Int = 600) -> Int {
    let available = max(screenWidthDp - contentPaddingDp, 1)
    let videoFraction = min(max(Float(screenHeightDp) / Float(available) * 1.08, LIVE_SPLIT_VIDEO_MIN_FRACTION), LIVE_SPLIT_VIDEO_MAX_FRACTION)
    return min(Int((Float(available) * (1 - videoFraction)).rounded()), LIVE_SPLIT_CHAT_MAX_WIDTH_DP)
}

func shouldApplyLiveTopControlSystemInsets(layoutMode: LiveRoomLayoutMode, isFullscreen: Bool) -> Bool {
    isFullscreen || layoutMode == .portraitVerticalOverlay
}

func shouldApplyLiveBottomControlSystemInsets(layoutMode: LiveRoomLayoutMode, isFullscreen: Bool, hasReservedBottomOverlay: Bool) -> Bool {
    isFullscreen || (layoutMode == .portraitVerticalOverlay && hasReservedBottomOverlay)
}

func shouldShowLivePlayerControlsTopBar(layoutMode: LiveRoomLayoutMode, isFullscreen: Bool) -> Bool {
    isFullscreen || layoutMode != .portraitVerticalOverlay
}

func shouldShowLivePlayerBackInTopBar(layoutMode: LiveRoomLayoutMode, isFullscreen: Bool) -> Bool {
    isFullscreen || layoutMode == .landscapeSplit
}

func shouldPlaceLiveHeaderInSplitSidebar(layoutMode: LiveRoomLayoutMode, isFullscreen: Bool) -> Bool {
    !isFullscreen && layoutMode == .landscapeSplit
}

func resolveLiveControlsBottomPaddingDp(layoutMode: LiveRoomLayoutMode, isFullscreen: Bool) -> Int {
    (!isFullscreen && layoutMode == .portraitVerticalOverlay) ? LIVE_INPUT_HEIGHT_DP : 0
}

func resolveLiveVerticalChatBottomGapDp(controlsVisible: Bool) -> Int {
    controlsVisible ? LIVE_VERTICAL_CHAT_CONTROLS_GAP_DP : LIVE_VERTICAL_CHAT_IDLE_GAP_DP
}

func shouldShowDirectLiveQualityAction(maxWidthDp: Float, fontScale: Float, isFullscreen: Bool) -> Bool {
    let scale = max(fontScale, 1)
    return isFullscreen || maxWidthDp >= 320 * scale
}

func shouldShowLandscapeSendDanmakuBar(maxWidthDp: Float, fontScale: Float, isFullscreen: Bool) -> Bool {
    let scale = max(fontScale, 1)
    return isFullscreen && maxWidthDp >= 520 * scale
}

func shouldShowLiveQuickChipsRow(layoutMode: LiveRoomLayoutMode, isFullscreen: Bool) -> Bool {
    !isFullscreen && (layoutMode == .portraitPanel || layoutMode == .portraitVerticalOverlay)
}

/// 竖屏顶栏高能榜头像数随可用宽度与字体缩放分级降级，窄屏和大字优先保留主播名与关注入口。
func resolveLiveHeaderAudienceAvatarCount(widthDp: Float, fontScale: Float, inSplitSidebar: Bool) -> Int {
    if inSplitSidebar { return 0 }
    let effectiveWidth = widthDp / max(fontScale, 1)
    if effectiveWidth < 340 { return 0 }
    if effectiveWidth < 400 { return 2 }
    return 3
}

func normalizeLiveInteractionWindowAlpha(_ alpha: Float) -> Float {
    if !alpha.isFinite { return LIVE_INTERACTION_WINDOW_ALPHA_PRESETS[0] }
    return min(max(alpha, 0.35), 1)
}

func nextLiveInteractionWindowAlpha(_ currentAlpha: Float) -> Float {
    let normalized = normalizeLiveInteractionWindowAlpha(currentAlpha)
    var nearestIndex = 0
    var bestDistance = Float.infinity
    for (index, preset) in LIVE_INTERACTION_WINDOW_ALPHA_PRESETS.enumerated() {
        let distance = abs(preset - normalized)
        if distance < bestDistance { bestDistance = distance; nearestIndex = index }
    }
    return LIVE_INTERACTION_WINDOW_ALPHA_PRESETS[(nearestIndex + 1) % LIVE_INTERACTION_WINDOW_ALPHA_PRESETS.count]
}

func resolveLiveInteractionWindowSizeDp(windowWidthDp: Float, windowHeightDp: Float, collapsed: Bool, expandedSize: Bool) -> (width: Float, height: Float) {
    let safeWidth = max(windowWidthDp, 160)
    let safeHeight = max(windowHeightDp, 120)
    let widthCap: Float = expandedSize ? 360 : 280
    let widthRatio: Float = expandedSize ? 0.44 : 0.35
    let width = max(min(widthCap, safeWidth * widthRatio), min(200, safeWidth - 16))
    if collapsed { return (width, 48) }
    let heightCap: Float = expandedSize ? 420 : 300
    let heightRatio: Float = expandedSize ? 0.78 : 0.65
    let height = max(min(heightCap, safeHeight * heightRatio), min(160, safeHeight - 16))
    return (width, height)
}

func filterRelatedLiveRooms(rooms: [(roomId: Int64, title: String)], currentRoomId: Int64, limit: Int = 24) -> [(roomId: Int64, title: String)] {
    if rooms.isEmpty || limit <= 0 { return [] }
    var seen = Set<Int64>()
    var result: [(roomId: Int64, title: String)] = []
    for room in rooms {
        if room.roomId <= 0 || room.roomId == currentRoomId { continue }
        if !seen.insert(room.roomId).inserted { continue }
        result.append(room)
        if result.count >= limit { break }
    }
    return result
}

func formatLiveDuration(liveStartTimeSeconds: Int64, nowMillis: Int64 = Int64(Date().timeIntervalSince1970 * 1000)) -> String {
    if liveStartTimeSeconds <= 0 || nowMillis <= liveStartTimeSeconds * 1000 { return "" }
    let totalMinutes = max((nowMillis - liveStartTimeSeconds * 1000) / 60_000, 0)
    if totalMinutes <= 0 { return "刚刚开播" }
    let hours = totalMinutes / 60
    let minutes = totalMinutes % 60
    var output = "开播"
    if hours > 0 { output += "\(hours)小时" }
    if minutes > 0 || hours == 0 { output += "\(minutes)分钟" }
    return output
}

func formatLiveViewerCount(_ count: Int, statFormatter: (Int64) -> String = { String($0) }) -> String {
    count <= 0 ? "-" : statFormatter(Int64(count))
}

/// 未就绪的尺寸不覆盖详情方向；像素宽高比参与实际画面方向判断。
func resolveLiveVideoIsPortrait(width: Int, height: Int, pixelRatio: Float = 1) -> Bool? {
    if width <= 0 || height <= 0 || !pixelRatio.isFinite || pixelRatio <= 0 { return nil }
    return Float(width) * pixelRatio < Float(height)
}