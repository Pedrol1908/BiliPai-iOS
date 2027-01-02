import Foundation

/// 上游 settings/SettingsDiscoveryPolicy.kt 的 Swift 对照：外观/播放场景配方定义、隐藏亮点配置与发现入口。
extension AppearanceSceneRecipe {
    var title: String {
        switch self {
        case .nativeMd3: return "纯净原生 MD3"
        case .fluidMiuix: return "澎湃灵动 Miuix"
        case .liquidGlass: return "液态玻璃通透"
        case .midnightAmoled: return "深夜纯黑护眼"
        }
    }

    var subtitle: String {
        switch self {
        case .nativeMd3: return "动态取色 · 轻快省电"
        case .fluidMiuix: return "细腻留白 · 柔和层次"
        case .liquidGlass: return "动态取色 · 光学折射材质"
        case .midnightAmoled: return "AMOLED 纯黑 · 夜间不刺眼"
        }
    }

    var summaryToast: String {
        "已应用「\(title)」配方"
    }

    var requiresAndroid13: Bool {
        self == .liquidGlass
    }
}

enum PlaybackSceneRecipe: String, CaseIterable, Equatable {
    case bingeImmersive = "BINGE_IMMERSIVE"
    case lateNightPodcast = "LATE_NIGHT_PODCAST"
    case speedRunner = "SPEED_RUNNER"

    var title: String {
        switch self {
        case .bingeImmersive: return "追番沉浸"
        case .lateNightPodcast: return "深夜听播客"
        case .speedRunner: return "极速刷片"
        }
    }

    var subtitle: String {
        switch self {
        case .bingeImmersive: return "自动连播 · 动态环境光"
        case .lateNightPodcast: return "后台播放 · 响度均衡 · 20s 渐弱"
        case .speedRunner: return "长按锁倍速 · 双指调速 · 自动连播"
        }
    }

    var summaryToast: String {
        "已应用「\(title)」配方"
    }
}

struct SettingsHiddenGem: Equatable {
    var id: String
    var title: String
    var description: String
    var searchQuery: String
    var target: SettingsSearchTarget
    var focusId: String? = nil
}

let SETTINGS_HIDDEN_GEMS: [SettingsHiddenGem] = [
    SettingsHiddenGem(id: "gem_ambient", title: "视频动态环境光", description: "画面色彩实时向播放器四周柔光弥散，暗光观影更有影院氛围。", searchQuery: "动态环境光", target: .playback, focusId: "playback_fullscreen"),
    SettingsHiddenGem(id: "gem_loudness", title: "响度均衡与渐弱淡出", description: "平衡不同 UP 主忽大忽小的音量，深夜听视频定时结束还能平滑降音。", searchQuery: "响度均衡", target: .playback, focusId: "playback_mini_player"),
    SettingsHiddenGem(id: "gem_speed_gestures", title: "长按锁倍速与双指调速", description: "长按倍速后下滑即可锁定，双手刷片也能用双指自由滑动调节倍速。", searchQuery: "长按锁倍速", target: .playback, focusId: "playback_speed"),
    SettingsHiddenGem(id: "gem_haptic_scenes", title: "分场景精细触感反馈", description: "按操作场景独立调节振动强度与触感纹理。", searchQuery: "触感反馈", target: .animation, focusId: "animation_haptic_feedback_enabled"),
    SettingsHiddenGem(id: "gem_liquid_glass", title: "液态玻璃材质", description: "界面控件与面板使用通透折射材质与动态模糊。", searchQuery: "液态玻璃", target: .appearance, focusId: "appearance_liquid_glass"),
    SettingsHiddenGem(id: "gem_eye_care", title: "定时护眼", description: "按设定时段自动降低亮度并叠加暖色滤光，夜间观看更舒适。", searchQuery: "护眼", target: .plugins, focusId: "plugin_eye_protection")
]

func resolveSettingsHiddenGems(query: String = "") -> [SettingsHiddenGem] {
    let normalized = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    if normalized.isEmpty { return SETTINGS_HIDDEN_GEMS }
    return SETTINGS_HIDDEN_GEMS.filter { gem in
        gem.title.lowercased().contains(normalized) || gem.description.lowercased().contains(normalized) || gem.searchQuery.lowercased().contains(normalized)
    }
}

func resolveAvailableAppearanceRecipes(supportsAndroid13LiquidGlass: Bool = true) -> [AppearanceSceneRecipe] {
    AppearanceSceneRecipe.allCases.filter { !$0.requiresAndroid13 || supportsAndroid13LiquidGlass }
}

func resolveAppearanceRecipeSceneDefinitions(supportsAndroid13LiquidGlass: Bool = true) -> [(recipe: AppearanceSceneRecipe, title: String, subtitle: String, summaryToast: String)] {
    resolveAvailableAppearanceRecipes(supportsAndroid13LiquidGlass: supportsAndroid13LiquidGlass).map { ($0, $0.title, $0.subtitle, $0.summaryToast) }
}