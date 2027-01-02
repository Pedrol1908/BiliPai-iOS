import Foundation

/// 上游 live/LiveRoomTheme.kt 的 Swift 对照：直播间深色播放配色与用户主色；菜单材质跟随用户液态玻璃开关，关闭原生弹窗与顶栏/底栏模糊。
struct LiveRoomThemeConfigSpec: Equatable {
    var liquidControlsUseThemeColor: Bool = false
    var nativeMiuixPopupsEnabled: Bool = false
    var headerBlurEnabled: Bool = false
    var bottomBarBlurEnabled: Bool = false
    var progressiveTopBlurEnabled: Bool = false
    var progressiveTopFadeEnabled: Bool = false
    var usesDarkScheme: Bool = true
}

func resolveLiveRoomThemeConfigSpec() -> LiveRoomThemeConfigSpec { LiveRoomThemeConfigSpec() }

func shouldUseLiveRoomLiquidGlassMenu(userLiquidGlassEnabled: Bool) -> Bool { userLiquidGlassEnabled }