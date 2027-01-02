import Foundation

/// 上游 live/components/LiveRoomMedalPanel.kt 的 Swift 对照：直播间粉丝勋章面板（is_light/is_lighted 点亮判定、1500/2500ms 轻量刷新增量、背景色变化停止轮询）。
let LIVE_MEDAL_LIGHT_REFRESH_DELAYS_MS: [Int64] = [1500, 2500]

func isLiveRoomMedalLit(isLight: Int?, isLighted: Int?) -> Bool { isLight == 1 || isLighted == 1 }

func shouldStopLiveMedalLightPolling(updatedLit: Bool, initialBackgroundColor: Int64?, updatedBackgroundColor: Int64?) -> Bool {
    if updatedLit { return true }
    guard let initial = initialBackgroundColor, let updated = updatedBackgroundColor else { return false }
    return updated != initial
}

struct LiveRoomMedalPanelSpec: Equatable {
    var isLit: Bool
    var autoWear: Bool
    var panelVisible: Bool
    var lightPollingStopped: Bool
    var refreshDelaysMs: [Int64] = LIVE_MEDAL_LIGHT_REFRESH_DELAYS_MS
    var showsMetallicGlow: Bool
}

func resolveLiveRoomMedalPanelSpec(isLight: Int?, isLighted: Int?, autoWear: Bool, panelVisible: Bool, initialBackgroundColor: Int64?, updatedBackgroundColor: Int64?) -> LiveRoomMedalPanelSpec {
    let lit = isLiveRoomMedalLit(isLight: isLight, isLighted: isLighted)
    let stopped = shouldStopLiveMedalLightPolling(updatedLit: lit, initialBackgroundColor: initialBackgroundColor, updatedBackgroundColor: updatedBackgroundColor)
    return LiveRoomMedalPanelSpec(isLit: lit, autoWear: autoWear, panelVisible: panelVisible, lightPollingStopped: stopped, showsMetallicGlow: lit && panelVisible)
}