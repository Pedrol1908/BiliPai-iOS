import Foundation

/// 上游 settings/SettingsSceneRecipesSection.kt 的 Swift 对照：设置场景配方栏（外观 4 配方 MD3/Miuix/液态玻璃/AMOLED、播放 3 配方 沉浸/深夜播客/极速，含图标语义与默认展开排序）。
enum AppearanceSceneRecipeSpec: String, Equatable, CaseIterable {
    case nativeMd3 = "NATIVE_MD3", fluidMiuix = "FLUID_MIUIX", liquidGlass = "LIQUID_GLASS", midnightAmoled = "MIDNIGHT_AMOLED"

    var semanticIconName: String {
        switch self {
        case .nativeMd3: return "palette"
        case .fluidMiuix: return "tune"
        case .liquidGlass: return "autoAwesome"
        case .midnightAmoled: return "darkMode"
        }
    }
}

enum PlaybackSceneRecipeSpec: String, Equatable, CaseIterable {
    case bingeImmersive = "BINGE_IMMERSIVE", lateNightPodcast = "LATE_NIGHT_PODCAST", speedRunner = "SPEED_RUNNER"

    var semanticIconName: String {
        switch self {
        case .bingeImmersive: return "movie"
        case .lateNightPodcast: return "headphones"
        case .speedRunner: return "bolt"
        }
    }
}

struct SettingsSceneRecipesSpec: Equatable {
    var appearanceRecipes: [AppearanceSceneRecipeSpec]
    var playbackRecipes: [PlaybackSceneRecipeSpec]
    var showsSpotlightCard: Bool
    var canUndoAppearance: Bool
    var canUndoPlayback: Bool
}

func resolveSettingsSceneRecipesSpec(showRecipes: Bool, canUndoAppearance: Bool, canUndoPlayback: Bool) -> SettingsSceneRecipesSpec {
    SettingsSceneRecipesSpec(appearanceRecipes: showRecipes ? AppearanceSceneRecipeSpec.allCases : [], playbackRecipes: showRecipes ? PlaybackSceneRecipeSpec.allCases : [], showsSpotlightCard: showRecipes, canUndoAppearance: canUndoAppearance, canUndoPlayback: canUndoPlayback)
}