import Foundation

/// 上游 home/components/HomeTopTabFloatingDock.kt 的 Swift 对照：首页顶部标签悬浮坞（玻璃启用与下划线排除、折痕安全单侧 160dp 阈值、MD3/Miuix 工具栏判定）。
func shouldHomeTopTabUseFloatingBottomBarDock(skinPlainStyle: Bool, hasSkinStickerIcons: Bool, presentation: String, liquidGlassEnabled: Bool, selectionIndicatorStyle: String) -> Bool {
    if skinPlainStyle || hasSkinStickerIcons { return false }
    if !liquidGlassEnabled { return false }
    let usesLegacyUnderline = presentation == "MATERIAL_UNDERLINE" && selectionIndicatorStyle == "MD3_UNDERLINE"
    return !usesLegacyUnderline
}

func shouldHomeTopTabChromeDrawOuterShell(drawOuterChrome: Bool, innerOwnsFloatingDock: Bool) -> Bool {
    drawOuterChrome && !innerOwnsFloatingDock
}

func shouldUseOfficialMd3HomeTopToolbar(uiStyle: String, liquidGlassEnabled: Bool) -> Bool {
    uiStyle == "MATERIAL3" && !liquidGlassEnabled
}

func shouldUseOfficialMiuixHomeTopTabs(uiStyle: String, liquidGlassEnabled: Bool) -> Bool {
    uiStyle == "MIUIX" && !liquidGlassEnabled
}

struct HomeTopTabHingeSafeSlotSpec: Equatable {
    var maxWidthDp: Float
    var alignment: String
}

func resolveHomeTopTabHingeSafeSlot(containerWidthDp: Float, maxDockWidthDp: Float, shouldAvoidHinge: Bool, hingeOrientation: String, hingeLeftDp: Float?, hingeRightDp: Float?, verticalDockPlacement: String?, hingeClearanceDp: Float = 12) -> HomeTopTabHingeSafeSlotSpec {
    let baseMax = max(min(containerWidthDp, maxDockWidthDp), 0)
    guard shouldAvoidHinge, hingeOrientation == "VERTICAL", containerWidthDp > 0 else {
        return HomeTopTabHingeSafeSlotSpec(maxWidthDp: baseMax, alignment: "CENTER")
    }
    let alignEnd = verticalDockPlacement == "RIGHT"
    let halfWidthDp: Float
    if let left = hingeLeftDp, let right = hingeRightDp, right >= left {
        halfWidthDp = max(alignEnd ? containerWidthDp - right - hingeClearanceDp : left - hingeClearanceDp, 0)
    } else {
        halfWidthDp = max(containerWidthDp * 0.5 - hingeClearanceDp, 0)
    }
    if halfWidthDp < 160 { return HomeTopTabHingeSafeSlotSpec(maxWidthDp: baseMax, alignment: "CENTER") }
    return HomeTopTabHingeSafeSlotSpec(maxWidthDp: min(baseMax, halfWidthDp), alignment: alignEnd ? "CENTER_END" : "CENTER_START")
}