import Foundation

/// 上游 home/components/FloatingBottomBarGeometry.kt 的 Swift 对照：悬浮底栏几何（1.35 指示器宽高比、64/24/16/10/14/8dp 上游 Dock 规格、高亮半径 1.2/0.5 系数与 0.95 阈值外的胶囊宽度 1..2dp）。
let FLOATING_DOCK_MIN_INDICATOR_ASPECT: Float = 1.35
let FLOATING_DOCK_PREDICTIVE_BACK_EDGE_DP: Float = 24
let MIUIX_UPSTREAM_DOCK_SHELL_HEIGHT_DP: Float = 64
let MIUIX_UPSTREAM_DOCK_SHELL_LENS_DP: Float = 24
let MIUIX_UPSTREAM_DOCK_PRESS_BLOOM_DP: Float = 16
let MIUIX_UPSTREAM_DOCK_INDICATOR_LENS_HEIGHT_DP: Float = 10
let MIUIX_UPSTREAM_DOCK_INDICATOR_LENS_AMOUNT_DP: Float = 14
let MIUIX_UPSTREAM_DOCK_INNER_SHADOW_RADIUS_DP: Float = 8
let FLOATING_DOCK_TAB_PRESS_SCALE_EXTRA: Float = 0.2
let DOCK_HIGHLIGHT_COMPACT_RADIUS_FACTOR: Float = 1.2
let DOCK_HIGHLIGHT_SLOT_COVER_FACTOR: Float = 0.5
let DOCK_PILL_HIGHLIGHT_BASE_WIDTH_DP: Float = 1
let DOCK_PILL_HIGHLIGHT_MAX_WIDTH_DP: Float = 2
let DOCK_PILL_HIGHLIGHT_ASPECT_SPAN: Float = 8
let FLOATING_DOCK_MAX_VELOCITY_SCALE_X: Float = 1.25
let FLOATING_DOCK_MAX_VELOCITY_SCALE_Y: Float = 1.2
let FLOATING_DOCK_PANEL_OFFSET_DP: Float = 4

func resolveDockInteractiveHighlightRadiusPx(shellMinDimensionPx: Float, tabWidthPx: Float) -> Float {
    max(max(shellMinDimensionPx, 0) * DOCK_HIGHLIGHT_COMPACT_RADIUS_FACTOR, max(tabWidthPx, 0) * DOCK_HIGHLIGHT_SLOT_COVER_FACTOR)
}

func resolveDockPillHighlightWidthDp(indicatorWidthDp: Float, indicatorHeightDp: Float) -> Float {
    if indicatorWidthDp <= 0 || indicatorHeightDp <= 0 { return DOCK_PILL_HIGHLIGHT_BASE_WIDTH_DP }
    let aspect = indicatorWidthDp / indicatorHeightDp
    let extra = min(max((aspect - FLOATING_DOCK_MIN_INDICATOR_ASPECT) / DOCK_PILL_HIGHLIGHT_ASPECT_SPAN, 0), 1)
    return DOCK_PILL_HIGHLIGHT_BASE_WIDTH_DP + extra * (DOCK_PILL_HIGHLIGHT_MAX_WIDTH_DP - DOCK_PILL_HIGHLIGHT_BASE_WIDTH_DP)
}

func resolveFloatingDockGeometryScale(shellHeightDp: Float, referenceShellHeightDp: Float = MIUIX_UPSTREAM_DOCK_SHELL_HEIGHT_DP) -> Float {
    if shellHeightDp <= 0 || referenceShellHeightDp <= 0 { return 0 }
    return min(max(shellHeightDp / referenceShellHeightDp, 0), 1)
}

func resolveCompactDockLensDp(shellHeightDp: Float) -> Float { MIUIX_UPSTREAM_DOCK_SHELL_LENS_DP * resolveFloatingDockGeometryScale(shellHeightDp: shellHeightDp) }
func resolveCompactDockPressBloomDp(shellHeightDp: Float) -> Float { MIUIX_UPSTREAM_DOCK_PRESS_BLOOM_DP * resolveFloatingDockGeometryScale(shellHeightDp: shellHeightDp) }
func resolveVerticalDockShellStretchScale(shellLengthPx: Float, bloomPx: Float, progress: Float) -> Float { 1 + bloomPx / max(shellLengthPx, 1) * progress }
func resolveFloatingDockEffectPaddingDp(refractionAmountDp: Float, pressBloomDp: Float) -> Float { max(refractionAmountDp, 0) + max(pressBloomDp, 0) }