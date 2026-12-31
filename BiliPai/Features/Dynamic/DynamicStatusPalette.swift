import Foundation

/// 上游 DynamicStatusPalette.kt 的 Swift 对照：动态点赞状态颜色（Miuix 用主色，其余主题用 tertiary）。
struct DynamicColorScheme: Equatable {
    var tertiary: ProfileChromeColor
    var miuixPrimary: ProfileChromeColor? = nil
}

func resolveDynamicLikedColor(colorScheme: DynamicColorScheme) -> ProfileChromeColor {
    colorScheme.tertiary
}

enum DynamicStatusPalette {
    static func liked(colorScheme: DynamicColorScheme, isMiuix: Bool = false) -> ProfileChromeColor {
        if isMiuix, let primary = colorScheme.miuixPrimary { return primary }
        return resolveDynamicLikedColor(colorScheme: colorScheme)
    }
}