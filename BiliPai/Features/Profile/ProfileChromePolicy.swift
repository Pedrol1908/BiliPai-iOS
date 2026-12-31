import Foundation

/// 上游 ProfileChromePolicy.kt 的 Swift 对照：个人中心头图/内容区配色、不透明表面与头图顶栏图标颜色判定。
struct ProfileChromeColor: Equatable {
    var red: Float
    var green: Float
    var blue: Float
    var alpha: Float

    static let white = ProfileChromeColor(red: 1, green: 1, blue: 1, alpha: 1)
    static let black = ProfileChromeColor(red: 0, green: 0, blue: 0, alpha: 1)

    func withAlpha(_ value: Float) -> ProfileChromeColor {
        ProfileChromeColor(red: red, green: green, blue: blue, alpha: min(max(value, 0), 1))
    }
}

struct ProfileHeroChrome: Equatable {
    let textColor: ProfileChromeColor
    let secondaryTextColor: ProfileChromeColor
    let scrimTopAlpha: Float
    let scrimBottomAlpha: Float
    let avatarBorderColor: ProfileChromeColor
    let actionButtonContentColor: ProfileChromeColor
    let actionButtonBorderAlpha: Float
    let metaChipContainerColor: ProfileChromeColor
    let metaChipBorderColor: ProfileChromeColor
    let useLightStatusBarIcons: Bool
}

struct ProfileContentChrome: Equatable {
    let surfaceColor: ProfileChromeColor
    let onSurfaceColor: ProfileChromeColor
    let onSurfaceVariantColor: ProfileChromeColor
    let primaryColor: ProfileChromeColor
    let sheetGradientTopColor: ProfileChromeColor
    let sheetGradientBottomColor: ProfileChromeColor
    let cardContainerColor: ProfileChromeColor
    let cardMetadataColor: ProfileChromeColor
    let cardBorderColor: ProfileChromeColor
    let cardShadowElevationDp: Int
    let sheetShadowElevationDp: Int
    let sheetBorderColor: ProfileChromeColor
}

struct ProfileBannerLuminanceBand: Equatable {
    var mean: Float
}

let PROFILE_BANNER_LIGHT_LUMINANCE: Float = 0.6

enum ProfileChromePolicy {
    static func resolveProfileHeroChrome(hasWallpaper: Bool, isDarkTheme: Bool, onSurfaceColor: ProfileChromeColor, onSurfaceVariantColor: ProfileChromeColor) -> ProfileHeroChrome {
        if hasWallpaper {
            return ProfileHeroChrome(textColor: .white, secondaryTextColor: .white.withAlpha(0.72), scrimTopAlpha: 0, scrimBottomAlpha: 0, avatarBorderColor: .white.withAlpha(0.88), actionButtonContentColor: .white, actionButtonBorderAlpha: 0.42, metaChipContainerColor: .black.withAlpha(0.22), metaChipBorderColor: .white.withAlpha(0.22), useLightStatusBarIcons: false)
        }
        return ProfileHeroChrome(textColor: onSurfaceColor, secondaryTextColor: onSurfaceVariantColor, scrimTopAlpha: 0, scrimBottomAlpha: 0, avatarBorderColor: onSurfaceColor.withAlpha(0.16), actionButtonContentColor: onSurfaceColor, actionButtonBorderAlpha: 0.28, metaChipContainerColor: onSurfaceColor.withAlpha(0.06), metaChipBorderColor: onSurfaceColor.withAlpha(0.12), useLightStatusBarIcons: !isDarkTheme)
    }

    static func resolveProfileContentChrome(surfaceColor: ProfileChromeColor, onSurfaceColor: ProfileChromeColor, onSurfaceVariantColor: ProfileChromeColor, primaryColor: ProfileChromeColor, surfaceContainerLowColor: ProfileChromeColor, surfaceContainerHighColor: ProfileChromeColor, surfaceContainerHighestColor: ProfileChromeColor, outlineVariantColor: ProfileChromeColor, isDarkTheme: Bool) -> ProfileContentChrome {
        ProfileContentChrome(surfaceColor: surfaceColor, onSurfaceColor: onSurfaceColor, onSurfaceVariantColor: onSurfaceVariantColor, primaryColor: primaryColor, sheetGradientTopColor: surfaceContainerLowColor, sheetGradientBottomColor: surfaceColor, cardContainerColor: surfaceContainerHighColor, cardMetadataColor: surfaceContainerHighestColor, cardBorderColor: outlineVariantColor.withAlpha(isDarkTheme ? 0.28 : 0.22), cardShadowElevationDp: isDarkTheme ? 0 : 1, sheetShadowElevationDp: isDarkTheme ? 0 : 2, sheetBorderColor: onSurfaceColor.withAlpha(isDarkTheme ? 0.08 : 0.04))
    }

    static func resolveProfileContentUsesOpaqueSurface(hasWallpaper: Bool) -> Bool { true }

    static func resolveProfileHeroUsesWallpaperBackground(hasWallpaper: Bool) -> Bool { hasWallpaper }

    static func resolveProfileTabletHeaderSurfaceChrome(isDarkTheme: Bool, onSurfaceColor: ProfileChromeColor, onSurfaceVariantColor: ProfileChromeColor) -> ProfileHeroChrome {
        resolveProfileHeroChrome(hasWallpaper: false, isDarkTheme: isDarkTheme, onSurfaceColor: onSurfaceColor, onSurfaceVariantColor: onSurfaceVariantColor)
    }

    static func resolveProfileBannerTopBarContentColor(topBand: ProfileBannerLuminanceBand?) -> ProfileChromeColor? {
        guard let mean = topBand?.mean, mean.isFinite else { return nil }
        return mean >= PROFILE_BANNER_LIGHT_LUMINANCE ? .black : .white
    }
}