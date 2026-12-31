import Foundation

/// 上游 HomeSystemBarsPolicy.kt 的 Swift 对照：首页系统栏接管与状态栏深色图标判定。
enum HomeSkinTonePolicy: Equatable { case auto, forceLightBg, forceDarkBg }

enum HomeSystemBarsPolicy {
    static func shouldApplyHomeSystemBars(isTopLevelActive: Bool) -> Bool { isTopLevelActive }

    static func resolveHomeStatusBarDarkIcons(hasTopSkinArtwork: Bool, skinColorMode: String?, topSkinTintIsLight: Bool, defaultBackgroundIsLight: Bool, sampledTopArtworkLuminance: Float? = nil, skinForegroundLuminance: Float? = nil, tonePolicy: HomeSkinTonePolicy = .auto) -> Bool {
        if !hasTopSkinArtwork { return defaultBackgroundIsLight }
        if tonePolicy == .forceLightBg { return true }
        if tonePolicy == .forceDarkBg { return false }
        if let sampledTopArtworkLuminance { return sampledTopArtworkLuminance > 0.52 }
        if let skinForegroundLuminance, skinForegroundLuminance < 0.42 { return true }
        switch (skinColorMode ?? "").trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "dark": return false
        case "light": return true
        default: return topSkinTintIsLight
        }
    }
}