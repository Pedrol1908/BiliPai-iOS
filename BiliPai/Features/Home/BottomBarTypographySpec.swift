import Foundation

/// 上游 BottomBarTypographySpec.kt 的 Swift 对照：Dock 标签字号/行高按 fontScale 封顶（1.15x 反比抵消）。
let DOCK_LABEL_FONT_SCALE_CAP: Float = 1.15

struct DockLabelTypographySpec: Equatable {
    var labelMediumFontSize: Float? = nil
    var labelMediumLineHeight: Float? = nil
    var labelSmallFontSize: Float? = nil
    var labelSmallLineHeight: Float? = nil
    var titleSmallFontSize: Float? = nil
    var titleSmallLineHeight: Float? = nil
}

enum BottomBarTypographySpec {
    private static func dockLabelSp(baseSp: Float, fontScale: Float) -> Float {
        let safeFontScale = max(fontScale, 0.01)
        let cappedScale = min(safeFontScale, DOCK_LABEL_FONT_SCALE_CAP)
        return baseSp * cappedScale / safeFontScale
    }

    private static func resolveThemeSp(_ unit: Float?, fallbackSp: Float) -> Float {
        unit ?? fallbackSp
    }

    static func resolveBottomBarSkinDockLabelFontSize(fontScale: Float = 1, typography: DockLabelTypographySpec? = nil) -> Float {
        dockLabelSp(baseSp: resolveThemeSp(typography?.labelMediumFontSize, fallbackSp: 12), fontScale: fontScale)
    }

    static func resolveBottomBarSkinDockLabelLineHeight(fontScale: Float = 1, typography: DockLabelTypographySpec? = nil) -> Float {
        dockLabelSp(baseSp: resolveThemeSp(typography?.labelMediumLineHeight, fallbackSp: 18), fontScale: fontScale)
    }

    static func resolveFloatingDockIconAndTextLabelFontSize(fontScale: Float = 1, typography: DockLabelTypographySpec? = nil) -> Float {
        dockLabelSp(baseSp: resolveThemeSp(typography?.labelSmallFontSize, fallbackSp: 11), fontScale: fontScale)
    }

    static func resolveFloatingDockTextOnlyLabelFontSize(fontScale: Float = 1, typography: DockLabelTypographySpec? = nil) -> Float {
        dockLabelSp(baseSp: resolveThemeSp(typography?.titleSmallFontSize, fallbackSp: 15), fontScale: fontScale)
    }

    static func resolveFloatingDockLabelLineHeight(showIcon: Bool, fontScale: Float = 1, typography: DockLabelTypographySpec? = nil) -> Float {
        let base = showIcon ? resolveThemeSp(typography?.labelSmallLineHeight, fallbackSp: 14) : resolveThemeSp(typography?.titleSmallLineHeight, fallbackSp: 19)
        return dockLabelSp(baseSp: base, fontScale: fontScale)
    }

    static func resolveFloatingDockLabelFontSize(showIcon: Bool, showText: Bool, fontScale: Float = 1, typography: DockLabelTypographySpec? = nil) -> Float {
        if !showText { return 0 }
        if showIcon { return resolveFloatingDockIconAndTextLabelFontSize(fontScale: fontScale, typography: typography) }
        return resolveFloatingDockTextOnlyLabelFontSize(fontScale: fontScale, typography: typography)
    }
}