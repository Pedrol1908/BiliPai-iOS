import Foundation

/// 上游 HomeVideoGlassBadgeStylePolicy.kt 的 Swift 对照：卡片角标效果模式到玻璃/纯色视觉决策。
enum HomeCardBadgeEffectMode: Equatable {
    case off, softGlass, lightBlur
}

enum HomeVideoBadgeStyle: Equatable {
    case glass, plain
}

struct HomeVideoGlassBadgeStylePolicy: Equatable {
    let coverStyle: HomeVideoBadgeStyle
    let infoStyle: HomeVideoBadgeStyle
}

struct HomeCardBadgeEffectVisual: Equatable {
    let coverStyle: HomeVideoBadgeStyle
    let infoStyle: HomeVideoBadgeStyle
    let glassEnabled: Bool
    let blurEnabled: Bool
    let useRealtimeHaze: Bool
    let effectiveMode: HomeCardBadgeEffectMode
}

func resolveHomeCardBadgeEffectVisual(mode: HomeCardBadgeEffectMode, scrollLiteModeEnabled: Bool, hasHazeState: Bool = false) -> HomeCardBadgeEffectVisual {
    switch mode {
    case .off:
        return HomeCardBadgeEffectVisual(coverStyle: .plain, infoStyle: .plain, glassEnabled: false, blurEnabled: false, useRealtimeHaze: false, effectiveMode: .off)
    case .softGlass:
        return HomeCardBadgeEffectVisual(coverStyle: .glass, infoStyle: .glass, glassEnabled: true, blurEnabled: false, useRealtimeHaze: false, effectiveMode: .softGlass)
    case .lightBlur:
        return HomeCardBadgeEffectVisual(coverStyle: .glass, infoStyle: .glass, glassEnabled: true, blurEnabled: true, useRealtimeHaze: hasHazeState, effectiveMode: .lightBlur)
    }
}

func resolveHomeVideoGlassBadgeStylePolicy(showCoverGlassBadges: Bool, showInfoGlassBadges: Bool) -> HomeVideoGlassBadgeStylePolicy {
    let mode: HomeCardBadgeEffectMode = (showCoverGlassBadges || showInfoGlassBadges) ? .softGlass : .off
    let visual = resolveHomeCardBadgeEffectVisual(mode: mode, scrollLiteModeEnabled: false, hasHazeState: false)
    return HomeVideoGlassBadgeStylePolicy(coverStyle: showCoverGlassBadges ? visual.coverStyle : .plain, infoStyle: showInfoGlassBadges ? visual.infoStyle : .plain)
}