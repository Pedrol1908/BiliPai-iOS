import Foundation

/// 上游 video/ui/section/PlayerPageBackdrop.kt 的 Swift 对照：播放页背板（仅允许玻璃录制时捕获、折叠屏暂停、窗口坐标对齐与来源绑定）。
struct PlayerPageBackdropSpec: Equatable {
    var visible: Bool
    var recordingAllowed: Bool
    var foldableBackdropPaused: Bool
    var capturesWindowBounds: Bool = true
    var clipsToBounds: Bool = true
    var usesChromeBackdropSource: Bool = true
}

func resolvePlayerPageBackdropSpec(pageActive: Bool, recordingAllowed: Bool, foldableBackdropPaused: Bool, hasSource: Bool) -> PlayerPageBackdropSpec {
    let visible = pageActive && recordingAllowed && !foldableBackdropPaused && hasSource
    return PlayerPageBackdropSpec(visible: visible, recordingAllowed: recordingAllowed, foldableBackdropPaused: foldableBackdropPaused)
}

func shouldPausePlayerPageBackdrop(foldableBackdropPaused: Bool, recordingAllowed: Bool) -> Bool { foldableBackdropPaused || !recordingAllowed }