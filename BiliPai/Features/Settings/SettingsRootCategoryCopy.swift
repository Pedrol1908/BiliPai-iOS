import Foundation

/// 上游 SettingsRootCategoryCopy.kt 的 Swift 对照：设置根分类标题与副标题。
enum SettingsRootCategory: String, CaseIterable, Identifiable {
    case appearanceTheme, animationHaptics, playbackQuality, homeRecommendation, navigationInteraction, privacyPermission, storageBackup, pluginsExtensions, gamepadControl, systemAbout, other
    var id: String { rawValue }

    var title: String {
        switch self {
        case .appearanceTheme: return "外观与主题"
        case .animationHaptics: return "动画与触感"
        case .playbackQuality: return "播放与画质"
        case .homeRecommendation: return "首页与推荐"
        case .navigationInteraction: return "导航与交互"
        case .privacyPermission: return "隐私与权限"
        case .storageBackup: return "存储与备份"
        case .pluginsExtensions: return "插件与扩展"
        case .gamepadControl: return "手柄控制"
        case .systemAbout: return "支持与关于"
        case .other: return "设置"
        }
    }

    var subtitle: String {
        switch self {
        case .appearanceTheme: return "主题、色彩与界面外观"
        case .animationHaptics: return "动效与触感反馈"
        case .playbackQuality: return "播放器、画质与解码"
        case .homeRecommendation: return "首页布局与推荐偏好"
        case .navigationInteraction: return "底栏、手势与交互"
        case .privacyPermission: return "隐私保护与权限管理"
        case .storageBackup: return "缓存、下载与数据备份"
        case .pluginsExtensions: return "插件与扩展能力"
        case .gamepadControl: return "游戏手柄按键映射"
        case .systemAbout: return "版本、更新与开源许可"
        case .other: return "设置"
        }
    }
}