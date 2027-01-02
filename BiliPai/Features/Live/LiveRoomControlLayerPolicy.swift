import Foundation

/// 上游 live/LiveRoomControlLayer.kt 的 Swift 对照：直播间控制层（控制显隐、画面比例切换、状态栏内边距、玻璃菜单源与自动隐藏）。
struct LiveRoomControlLayerSpec: Equatable {
    var controlsVisible: Bool
    var aspectRatioMode: String
    var appliesStatusBarPadding: Bool = true
    var usesGlassSurface: Bool
    var autoHideMillis: Int64 = 4000
    var canSwitchAspectRatio: Bool = true
}

func resolveLiveRoomControlLayerSpec(controlsVisible: Bool, liquidGlassEnabled: Bool, aspectRatioMode: String) -> LiveRoomControlLayerSpec {
    LiveRoomControlLayerSpec(controlsVisible: controlsVisible, aspectRatioMode: aspectRatioMode, usesGlassSurface: liquidGlassEnabled)
}

func shouldHideLiveRoomControls(idleMs: Int64, delayMs: Int64 = 4000) -> Bool { idleMs >= delayMs }
func resolveLiveRoomAspectRatioOptions() -> [String] { ["FIT", "FILL", "CROP"] }