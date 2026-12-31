import Foundation

/// 上游 MiniPlayerOverlayShellPolicy.kt 的 Swift 对照：悬浮迷你播放器外壳圆角/阴影/主题色适配。
struct MiniPlayerOverlayLayout: Equatable {
    var cardCornerRadiusDp: Int
    var cardElevationDp: Int
    var cardShadowDp: Int
    var seekHintCornerRadiusDp: Int
}

struct MiniPlayerChromeEffects: Equatable {
    var usesTonalContainerTreatment: Bool
}

struct MiniPlayerCompactChromeSpec: Equatable {
    var secondaryButtonCornerRadiusDp: Int
    var primaryCornerRadiusDp: Int
    var chipCornerRadiusDp: Int
}

struct MiniPlayerChromeProfile: Equatable {
    var effects: MiniPlayerChromeEffects
    var compactChromeSpec: MiniPlayerCompactChromeSpec
}

struct MiniPlayerOverlayShellVisual: Equatable {
    let cardCornerRadiusDp: Int
    let cardElevationDp: Int
    let cardShadowDp: Int
    let seekHintCornerRadiusDp: Int
    let useThemePrimaryAccent: Bool
}

enum MiniPlayerOverlayShellPolicy {
    static func resolveMiniPlayerOverlayShellVisual(layout: MiniPlayerOverlayLayout, chromeProfile: MiniPlayerChromeProfile) -> MiniPlayerOverlayShellVisual {
        if !chromeProfile.effects.usesTonalContainerTreatment {
            return MiniPlayerOverlayShellVisual(cardCornerRadiusDp: layout.cardCornerRadiusDp, cardElevationDp: layout.cardElevationDp, cardShadowDp: layout.cardShadowDp, seekHintCornerRadiusDp: layout.seekHintCornerRadiusDp, useThemePrimaryAccent: false)
        }
        let tokenCardCorner = chromeProfile.compactChromeSpec.secondaryButtonCornerRadiusDp
        let tokenFloatingCorner = chromeProfile.compactChromeSpec.primaryCornerRadiusDp
        let cardCorner = max((tokenCardCorner + tokenFloatingCorner) / 2, layout.cardCornerRadiusDp)
        let chipCorner = max(chromeProfile.compactChromeSpec.chipCornerRadiusDp, layout.seekHintCornerRadiusDp)
        let shadow = max(Int((Float(layout.cardShadowDp) * 0.55).rounded()), 6)
        return MiniPlayerOverlayShellVisual(cardCornerRadiusDp: cardCorner, cardElevationDp: 0, cardShadowDp: shadow, seekHintCornerRadiusDp: chipCorner, useThemePrimaryAccent: true)
    }
}