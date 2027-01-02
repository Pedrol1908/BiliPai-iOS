import Foundation

/// 上游 video/ui/components/DanmakuSettingsPanelHost.kt 的 Swift 对照：弹幕设置面板弹窗宿主（玻璃/原生材质分支、弹窗模糊背后效果、降低动效时退出动画直接 snap、返回关闭与窗格语义）。
struct DanmakuSettingsPanelHostSpec: Equatable {
    var usesGlassPanel: Bool
    var blursBehind: Bool
    var exitAnimationSnaps: Bool
    var backClosesPanel: Bool = true
    var paneTitle: String = "弹幕设置"
    var exitDurationMillis: Int64
}

func resolveDanmakuSettingsPanelHostSpec(liquidGlassEnabled: Bool, componentMotionEnabled: Bool, reduceMotion: Bool, lowBlurBudgetForced: Bool) -> DanmakuSettingsPanelHostSpec {
    let reduces = !componentMotionEnabled || reduceMotion
    return DanmakuSettingsPanelHostSpec(usesGlassPanel: liquidGlassEnabled, blursBehind: liquidGlassEnabled && !lowBlurBudgetForced, exitAnimationSnaps: reduces, exitDurationMillis: reduces ? 0 : 220)
}

func shouldDismissDanmakuSettingsPanelOnBack() -> Bool { true }
func resolveDanmakuSettingsPanelPaneTitle() -> String { "弹幕设置" }