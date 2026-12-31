import Foundation

/// 上游 GestureLevelOverlayPolicy.kt 的 Swift 对照：亮度/音量手势反馈的三种皮肤、布局对齐、颜色规格与图标档位。
enum GestureUiStyle: Equatable { case material3, miuix }
enum GestureVideoMode: Equatable { case brightness, volume, other }
enum GestureOverlayAlignment: Equatable { case center, centerEnd, centerStart, topCenter }
enum GestureLevelOverlayStyle: Equatable { case md3, ios, miuix }
enum GestureLevelKind: Equatable { case brightness, volume }
enum GestureLevelIcon: Equatable { case volumeOff, volumeMute, volumeDown, volumeUp, brightnessLow, brightnessMedium, brightnessHigh, lightMode, brightness4, brightness5, brightness6, brightness7 }

struct GestureColorScheme: Equatable {
    var primary: ProfileChromeColor
    var outlineVariant: ProfileChromeColor
}

struct GestureLevelOverlaySpec: Equatable {
    let style: GestureLevelOverlayStyle
    let kind: GestureLevelKind
    let alignment: GestureOverlayAlignment
    let showLabel: Bool
    let showPercentText: Bool
    let verticalRail: Bool
    let accentColor: ProfileChromeColor
    let trackColor: ProfileChromeColor
    let fillColor: ProfileChromeColor
    let containerColor: ProfileChromeColor
    let borderColor: ProfileChromeColor
    let iconTint: ProfileChromeColor
    let textColor: ProfileChromeColor
    let railWidthDp: Int
    let railHeightDp: Int
    let capsuleMinWidthDp: Int
    let iconSizeDp: Int
    let topInsetDp: Int
}

private func mixColor(_ a: ProfileChromeColor, _ b: ProfileChromeColor, _ fraction: Float) -> ProfileChromeColor {
    let f = min(max(fraction, 0), 1)
    return ProfileChromeColor(red: a.red + (b.red - a.red) * f, green: a.green + (b.green - a.green) * f, blue: a.blue + (b.blue - a.blue) * f, alpha: a.alpha + (b.alpha - a.alpha) * f)
}

func resolveGestureLevelOverlayStyle(presentation: AppTopTabPresentation, uiStyle: GestureUiStyle = .material3) -> GestureLevelOverlayStyle {
    if uiStyle == .miuix { return .miuix }
    switch presentation {
    case .tonalCapsule: return .miuix
    case .movingCapsule: return .ios
    case .materialUnderline: return .md3
    }
}

func resolveGestureLevelKind(mode: GestureVideoMode) -> GestureLevelKind? {
    switch mode {
    case .brightness: return .brightness
    case .volume: return .volume
    case .other: return nil
    }
}

func resolveGestureLevelOverlaySpec(style: GestureLevelOverlayStyle, kind: GestureLevelKind, percent: Float, brightnessColor: ProfileChromeColor, colorScheme: GestureColorScheme = GestureColorScheme(primary: ProfileChromeColor(argb: 0xFF6750A4), outlineVariant: ProfileChromeColor(argb: 0xFF79747E)), miuixContainerColor: ProfileChromeColor = ProfileChromeColor(argb: 0xE61A1A1A), miuixContentColor: ProfileChromeColor = .white) -> GestureLevelOverlaySpec {
    let progress = min(max(percent, 0), 1)
    let isVolume = kind == .volume
    let white = ProfileChromeColor.white
    let black = ProfileChromeColor.black
    switch style {
    case .md3:
        return GestureLevelOverlaySpec(style: style, kind: kind, alignment: .center, showLabel: false, showPercentText: true, verticalRail: false, accentColor: isVolume ? colorScheme.primary : brightnessColor, trackColor: white.withAlpha(0.18), fillColor: isVolume ? mixColor(colorScheme.primary, white, 0.30) : brightnessColor, containerColor: ProfileChromeColor(argb: 0xFF16181D).withAlpha(0.70), borderColor: colorScheme.outlineVariant, iconTint: white, textColor: white, railWidthDp: 0, railHeightDp: 0, capsuleMinWidthDp: 0, iconSizeDp: 26, topInsetDp: 0)
    case .ios:
        return GestureLevelOverlaySpec(style: style, kind: kind, alignment: isVolume ? .centerEnd : .centerStart, showLabel: true, showPercentText: true, verticalRail: false, accentColor: isVolume ? ProfileChromeColor(argb: 0xFF64D2FF) : brightnessColor, trackColor: white.withAlpha(0.22), fillColor: isVolume ? ProfileChromeColor(argb: 0xFF64D2FF) : brightnessColor, containerColor: black.withAlpha(0.52 + progress * 0.08), borderColor: white.withAlpha(0.28), iconTint: white, textColor: white, railWidthDp: 0, railHeightDp: 0, capsuleMinWidthDp: 148, iconSizeDp: 34, topInsetDp: 0)
    case .miuix:
        return GestureLevelOverlaySpec(style: style, kind: kind, alignment: .topCenter, showLabel: false, showPercentText: false, verticalRail: false, accentColor: isVolume ? ProfileChromeColor(argb: 0xFF0D84FF) : brightnessColor, trackColor: white.withAlpha(0.18), fillColor: isVolume ? ProfileChromeColor(argb: 0xFF0D84FF) : brightnessColor, containerColor: miuixContainerColor, borderColor: white.withAlpha(0.06), iconTint: miuixContentColor, textColor: miuixContentColor, railWidthDp: 186, railHeightDp: 40, capsuleMinWidthDp: 40, iconSizeDp: 22, topInsetDp: 32)
    }
}

func resolveGestureLevelIcon(style: GestureLevelOverlayStyle, kind: GestureLevelKind, percent: Float) -> GestureLevelIcon {
    let p = min(max(percent, 0), 1)
    switch kind {
    case .volume:
        switch style {
        case .md3, .miuix:
            if p < 0.01 { return .volumeOff }
            if p < 0.34 { return .volumeMute }
            if p < 0.67 { return .volumeDown }
            return .volumeUp
        case .ios:
            if p < 0.01 { return .volumeOff }
            if p < 0.45 { return .volumeDown }
            return .volumeUp
        }
    case .brightness:
        switch style {
        case .md3:
            if p < 0.34 { return .brightnessLow }
            if p < 0.67 { return .brightnessMedium }
            return .brightnessHigh
        case .ios:
            if p < 0.34 { return .brightnessLow }
            if p < 0.67 { return .lightMode }
            return .brightnessHigh
        case .miuix:
            if p < 0.20 { return .brightness4 }
            if p < 0.40 { return .brightness5 }
            if p < 0.70 { return .brightness6 }
            return .brightness7
        }
    }
}

func resolveGestureLevelLabel(_ kind: GestureLevelKind) -> String {
    kind == .brightness ? "亮度" : "音量"
}