import Foundation

/// 上游 video/screen/TabletDanmakuChromeState.kt 的 Swift 对照：平板/大屏弹幕开关状态与切换结果（关闭时清空弹幕）。
struct TabletDanmakuChromeState {
    let enabled: Bool
    let onToggle: () -> Void
}

struct TabletDanmakuToggleResult: Equatable {
    let enabled: Bool
    let shouldClear: Bool
}

func resolveTabletDanmakuToggle(currentEnabled: Bool) -> TabletDanmakuToggleResult {
    let newValue = !currentEnabled
    return TabletDanmakuToggleResult(enabled: newValue, shouldClear: !newValue)
}