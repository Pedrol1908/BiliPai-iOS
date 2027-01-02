import Foundation

/// 上游 video/ui/overlay/PlaybackOrderSelectionSheet.kt 的 Swift 对照：播放顺序选择弹层（全屏靠右/非全屏居中、无标题、当前项禁用且高亮、未选中项轻触发出 LIGHT 触感、选择后收起）。
enum PlaybackOrderPopupPlacementSpec: String, Equatable {
    case end = "END"
    case center = "CENTER"
}

struct PlaybackOrderSheetDefaultsSpec: Equatable {
    let placement: PlaybackOrderPopupPlacementSpec
    let showTitle: Bool
    let selectedItemEnabled: Bool
    let hapticOnTapWhenSelectable: String
    let dismissAfterSelect: Bool
}

func resolvePlaybackOrderSheetDefaultsSpec(isFullscreen: Bool = false) -> PlaybackOrderSheetDefaultsSpec {
    PlaybackOrderSheetDefaultsSpec(placement: isFullscreen ? .end : .center, showTitle: false, selectedItemEnabled: false, hapticOnTapWhenSelectable: "LIGHT", dismissAfterSelect: true)
}

func shouldTriggerPlaybackOrderSelectionHapticSpec(selected: Bool) -> Bool {
    !selected
}