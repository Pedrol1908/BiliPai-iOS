import Foundation

/// 上游 LiquidGlassSelectionContentPolicy.kt 的 Swift 对照：底栏液态玻璃选中内容色（可见/导出）与前景层级判定。
struct LiquidGlassSelectionColor: Equatable {
    var red: Float
    var green: Float
    var blue: Float
    var alpha: Float

    static func lerp(_ start: LiquidGlassSelectionColor, _ stop: LiquidGlassSelectionColor, fraction: Float) -> LiquidGlassSelectionColor {
        let f = min(max(fraction, 0), 1)
        return LiquidGlassSelectionColor(red: start.red + (stop.red - start.red) * f, green: start.green + (stop.green - start.green) * f, blue: start.blue + (stop.blue - start.blue) * f, alpha: start.alpha + (stop.alpha - start.alpha) * f)
    }
}

struct LiquidGlassSelectionContentColors: Equatable {
    let visibleColor: LiquidGlassSelectionColor
    let exportColor: LiquidGlassSelectionColor
}

enum LiquidGlassSelectionContentPolicy {
    static func resolveLiquidGlassSelectionContentColors(unselectedColor: LiquidGlassSelectionColor, selectedColor: LiquidGlassSelectionColor, themeWeight: Float, glassEnabled: Bool, indicatorProgress: Float, indicatorBackdropEnabled: Bool = true) -> LiquidGlassSelectionContentColors {
        LiquidGlassSelectionContentColors(
            visibleColor: resolveBottomBarGlassVisibleContentColor(unselectedColor: unselectedColor, selectedColor: selectedColor, themeWeight: themeWeight, glassEnabled: glassEnabled, indicatorProgress: indicatorProgress, indicatorBackdropEnabled: indicatorBackdropEnabled),
            exportColor: resolveBottomBarGlassExportContentColor(unselectedColor: unselectedColor, selectedColor: selectedColor, themeWeight: themeWeight, glassEnabled: glassEnabled)
        )
    }

    static func resolveBottomBarGlassVisibleContentColor(unselectedColor: LiquidGlassSelectionColor, selectedColor: LiquidGlassSelectionColor, themeWeight: Float, glassEnabled: Bool, indicatorProgress: Float, indicatorBackdropEnabled: Bool = true) -> LiquidGlassSelectionColor {
        if glassEnabled && indicatorBackdropEnabled && indicatorProgress > 0.001 { return unselectedColor }
        return LiquidGlassSelectionColor.lerp(unselectedColor, selectedColor, fraction: themeWeight)
    }

    static func resolveBottomBarGlassExportContentColor(unselectedColor: LiquidGlassSelectionColor, selectedColor: LiquidGlassSelectionColor, themeWeight: Float, glassEnabled: Bool) -> LiquidGlassSelectionColor {
        if glassEnabled { return unselectedColor }
        return LiquidGlassSelectionColor.lerp(unselectedColor, selectedColor, fraction: themeWeight)
    }

    static func shouldRenderBottomBarForegroundAboveIndicator(preset: BottomBarLiquidGlassPreset) -> Bool {
        switch preset {
        case .bilipaiTuned, .ios26Refined: return false
        }
    }
}