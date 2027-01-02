import Foundation

/// 上游 settings/SettingsFunctionIcon.kt 的 Swift 对照：设置分类图标配色索引（按根分类映射到共享偏好图标调色板）。
func resolveSettingsCategoryIconPaletteIndex(_ category: SettingsRootCategory) -> Int {
    switch category {
    case .appearanceTheme: return 9
    case .animationHaptics: return 8
    case .playbackQuality: return 2
    case .homeRecommendation: return 1
    case .navigationInteraction: return 0
    case .privacyPermission: return 3
    case .storageBackup: return 6
    case .pluginsExtensions: return 4
    case .gamepadControl: return 5
    case .systemAbout, .other: return 7
    }
}

func resolveSettingsFunctionIconPaletteSize() -> Int { 10 }