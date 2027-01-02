import Foundation

/// 上游 settings/screen/PluginCenterBottomDock.kt 的 Swift 对照：插件中心底部悬浮坞（内置/外部两 Tab、12dp 底边距 + 28dp 列表余量、宽度 236*字号 1..1.35 钳制与玻璃/模糊/无三态）。
enum PluginCenterTabSpec: String, Equatable, CaseIterable { case builtin = "BUILTIN", external = "EXTERNAL" }
let PLUGIN_CENTER_DOCK_BOTTOM_MARGIN_DP: Float = 12
let PLUGIN_CENTER_DOCK_EXTRA_LIST_CLEARANCE_DP: Float = 28

func resolveInitialPluginCenterTab(initialImportUrl: String?) -> PluginCenterTabSpec {
    let url = initialImportUrl?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    return url.isEmpty ? .builtin : .external
}

func resolvePluginCenterBottomDockWidthDp(containerWidthDp: Float, fontScale: Float = 1, minWidthDp: Float = 144) -> Float {
    if containerWidthDp <= 0 { return minWidthDp }
    let edgeMarginTotal: Float = 32
    let preferred: Float = 236 * min(max(fontScale, 1), 1.35)
    let maxAvailable = max(containerWidthDp - edgeMarginTotal, minWidthDp)
    return min(max(min(preferred, maxAvailable), minWidthDp), containerWidthDp)
}

func resolvePluginCenterBottomContentPaddingDp(hostBottomInsetDp: Float, dockHeightDp: Float) -> Float {
    max(hostBottomInsetDp, 0) + max(dockHeightDp, 0) + PLUGIN_CENTER_DOCK_BOTTOM_MARGIN_DP + PLUGIN_CENTER_DOCK_EXTRA_LIST_CLEARANCE_DP
}

func resolvePluginCenterFloatingBottomBarMode(effectiveGlassEnabled: Bool, blurEnabled: Bool, hasBackdrop: Bool) -> String {
    if effectiveGlassEnabled { return "LIQUID_GLASS" }
    if blurEnabled && hasBackdrop { return "BLUR" }
    return "NONE"
}